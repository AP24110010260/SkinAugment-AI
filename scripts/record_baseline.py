"""Record baseline EfficientNet-B0 predictions using the existing model.py.

This script is for local parity testing only. It:
- Reuses model.py without modifying model loading, preprocessing, or class order.
- Requires both the image folder and output JSON file to be OUTSIDE this repository
  so private photographs and predictions cannot accidentally be committed to Git.
- Never modifies the checkpoint or any repository files.

Usage:
    .venv/bin/python scripts/record_baseline.py \
        --images-dir /path/outside/repo/images \
        --output /path/outside/repo/baseline_predictions.json
"""

from __future__ import annotations

import argparse
import hashlib
import json
import os
import subprocess
import sys
from datetime import datetime, timezone
from pathlib import Path

from PIL import Image

REPO_ROOT = Path(__file__).resolve().parent.parent
CHECKPOINT_REL_PATH = Path("models/efficientnet_b0_phase4_best.pth")
SUPPORTED_EXTENSIONS = {".jpg", ".jpeg", ".png"}


def is_within_directory(path: Path, directory: Path) -> bool:
    """Return True if resolved path equals or is inside resolved directory."""
    try:
        path.resolve().relative_to(directory.resolve())
        return True
    except ValueError:
        return False


def sha256_file(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as handle:
        for chunk in iter(lambda: handle.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest()


def get_git_commit() -> str:
    try:
        result = subprocess.run(
            ["git", "rev-parse", "HEAD"],
            cwd=REPO_ROOT,
            check=True,
            capture_output=True,
            text=True,
        )
        return result.stdout.strip()
    except (OSError, subprocess.SubprocessError):
        return "unknown"


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description=(
            "Record baseline predictions from existing model.py on an external "
            "folder of JPG/PNG images, saving JSON results outside the repository."
        )
    )
    parser.add_argument(
        "--images-dir",
        required=True,
        help="Path to an external directory (outside this repo) containing JPG/PNG images.",
    )
    parser.add_argument(
        "--output",
        required=True,
        help="Path to an external JSON output file (outside this repo).",
    )
    return parser.parse_args()


def validate_external_paths(images_dir_raw: str, output_raw: str) -> tuple[Path, Path]:
    images_dir = Path(images_dir_raw).expanduser().resolve()
    output_path = Path(output_raw).expanduser().resolve()

    if is_within_directory(images_dir, REPO_ROOT):
        raise ValueError(
            f"--images-dir must be outside the repository ({REPO_ROOT}). "
            "Do not store private test images inside the repo."
        )
    if is_within_directory(output_path, REPO_ROOT):
        raise ValueError(
            f"--output must be outside the repository ({REPO_ROOT}). "
            "Do not save private prediction outputs inside the repo."
        )
    if not images_dir.exists() or not images_dir.is_dir():
        raise ValueError(f"--images-dir does not exist or is not a directory: {images_dir}")
    if output_path.exists() and output_path.is_dir():
        raise ValueError(f"--output must be a file path, not a directory: {output_path}")
    if output_path.suffix.lower() != ".json":
        raise ValueError(f"--output must end with .json: {output_path}")

    return images_dir, output_path


def collect_images(images_dir: Path) -> list[Path]:
    image_files = [
        entry
        for entry in sorted(images_dir.iterdir(), key=lambda p: p.name.lower())
        if entry.is_file()
        and not entry.name.startswith(".")
        and entry.suffix.lower() in SUPPORTED_EXTENSIONS
    ]
    if not image_files:
        raise ValueError(
            f"No supported JPG/JPEG/PNG images found in directory: {images_dir}"
        )
    return image_files


def main() -> int:
    args = parse_args()
    try:
        images_dir, output_path = validate_external_paths(args.images_dir, args.output)
        image_files = collect_images(images_dir)
    except ValueError as error:
        print(f"Error: {error}", file=sys.stderr)
        return 2

    # Import existing model.py untouched and load checkpoint relative to REPO_ROOT
    # because model.load_model() uses Path("models/efficientnet_b0_phase4_best.pth").
    sys.path.insert(0, str(REPO_ROOT))
    prev_cwd = Path.cwd()
    try:
        os.chdir(REPO_ROOT)
        import numpy as np
        import PIL
        import torch
        import torchvision
        import model as existing_model

        checkpoint_path = REPO_ROOT / CHECKPOINT_REL_PATH
        if not checkpoint_path.is_file():
            print(f"Error: Checkpoint not found at {checkpoint_path}", file=sys.stderr)
            return 1

        checkpoint_sha256 = sha256_file(checkpoint_path)
        net = existing_model.load_model()
        if net is None:
            print("Error: existing model.load_model() returned None.", file=sys.stderr)
            return 1

        records = []
        for image_path in image_files:
            with Image.open(image_path) as raw_img:
                width, height = raw_img.size
                image_mode = raw_img.mode
                image_format = raw_img.format
                # Reuse existing predict_image without altering preprocessing or class order.
                label, confidence, scores = existing_model.predict_image(net, raw_img)

            records.append(
                {
                    "filename": image_path.name,
                    "file_sha256": sha256_file(image_path),
                    "file_size_bytes": image_path.stat().st_size,
                    "image_format": image_format,
                    "original_mode": image_mode,
                    "original_size": [width, height],
                    "predicted_label": label,
                    "confidence": confidence,
                    "scores": {
                        name: scores[name] for name in existing_model.CLASS_NAMES
                    },
                }
            )

        payload = {
            "schema_version": 1,
            "note": (
                "Baseline predictions from existing model.predict_image (same path used by app.py). "
                "Keep this file private and outside Git."
            ),
            "recorded_at_utc": datetime.now(timezone.utc).isoformat(),
            "git_commit": get_git_commit(),
            "checkpoint_path": str(CHECKPOINT_REL_PATH),
            "checkpoint_sha256": checkpoint_sha256,
            "class_names": list(existing_model.CLASS_NAMES),
            "device": str(existing_model.DEVICE),
            "runtime": {
                "python": sys.version.split()[0],
                "torch": torch.__version__,
                "torchvision": torchvision.__version__,
                "pillow": PIL.__version__,
                "numpy": np.__version__,
            },
            "image_count": len(records),
            "predictions": records,
        }
    finally:
        os.chdir(prev_cwd)

    output_path.parent.mkdir(parents=True, exist_ok=True)
    # Write with owner-only permissions (0600) since outputs relate to private images.
    flags = os.O_WRONLY | os.O_CREAT | os.O_TRUNC
    fd = os.open(output_path, flags, 0o600)
    with os.fdopen(fd, "w", encoding="utf-8") as handle:
        json.dump(payload, handle, indent=2)
        handle.write("\n")

    print(f"Recorded {len(records)} baseline prediction(s) to: {output_path}")
    print(f"Checkpoint SHA-256: {checkpoint_sha256}")
    print(f"Class order: {list(existing_model.CLASS_NAMES)}")
    print("Keep the output file private and outside the repository.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
