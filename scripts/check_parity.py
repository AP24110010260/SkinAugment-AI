"""Compare FastAPI /predict output against Phase 1 baseline_predictions.json.

Verifies identical file SHA-256 hashes, predicted label, confidence, class
order, and all five class probabilities within the specified numerical tolerance.
Also measures peak RSS memory during inference.
"""

from __future__ import annotations

import argparse
import hashlib
import json
import mimetypes
import os
import resource
import secrets
import socket
import subprocess
import sys
import time
import urllib.request
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parent.parent


def sha256_file(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(1024 * 1024), b""):
            h.update(chunk)
    return h.hexdigest()


def find_free_port() -> int:
    with socket.socket(socket.AF_INET, socket.SOCK_STREAM) as s:
        s.bind(("127.0.0.1", 0))
        return int(s.getsockname()[1])


def post_file(url: str, image_path: Path, api_key: str, field: str = "file") -> dict:
    mime = mimetypes.guess_type(image_path.name)[0] or "application/octet-stream"
    if image_path.suffix.lower() in (".jpg", ".jpeg"):
        mime = "image/jpeg"
    elif image_path.suffix.lower() == ".png":
        mime = "image/png"
    boundary = f"----ParityBoundary{secrets.token_hex(8)}"
    data = image_path.read_bytes()
    body = (
        f"--{boundary}\r\n"
        f'Content-Disposition: form-data; name="{field}"; filename="{image_path.name}"\r\n'
        f"Content-Type: {mime}\r\n\r\n"
    ).encode("utf-8") + data + f"\r\n--{boundary}--\r\n".encode("utf-8")
    req = urllib.request.Request(
        url,
        data=body,
        headers={
            "Content-Type": f"multipart/form-data; boundary={boundary}",
            "X-API-Key": api_key,
        },
        method="POST",
    )
    with urllib.request.urlopen(req, timeout=60) as resp:
        return json.loads(resp.read().decode("utf-8"))


def get_process_rss_mib(pid: int) -> float | None:
    try:
        out = subprocess.check_output(["ps", "-o", "rss=", "-p", str(pid)], text=True).strip()
        return int(out) / 1024.0 if out else None
    except (OSError, ValueError, subprocess.SubprocessError):
        return None


def main() -> int:
    parser = argparse.ArgumentParser(description="Verify FastAPI vs Streamlit baseline parity.")
    parser.add_argument("--images-dir", required=True)
    parser.add_argument("--baseline", required=True)
    parser.add_argument("--tolerance", type=float, default=1e-5)
    parser.add_argument("--endpoint", default="/predict", choices=["/predict", "/gradcam"])
    args = parser.parse_args()

    images_dir = Path(args.images_dir).expanduser().resolve()
    baseline_path = Path(args.baseline).expanduser().resolve()
    baseline = json.loads(baseline_path.read_text(encoding="utf-8"))
    expected_classes = baseline["class_names"]

    api_key = secrets.token_urlsafe(32)
    port = find_free_port()
    env = os.environ.copy()
    env["INFERENCE_API_KEY"] = api_key
    env["MODEL_PATH"] = str(REPO_ROOT / "models" / "efficientnet_b0_phase4_best.pth")

    proc = subprocess.Popen(
        [
            sys.executable,
            "-m",
            "uvicorn",
            "inference_service.main:app",
            "--host",
            "127.0.0.1",
            "--port",
            str(port),
        ],
        cwd=REPO_ROOT,
        env=env,
        stdout=subprocess.PIPE,
        stderr=subprocess.STDOUT,
        text=True,
    )
    peak_rss_mib = 0.0
    try:
        url = f"http://127.0.0.1:{port}"
        ready = False
        for _ in range(80):
            try:
                with urllib.request.urlopen(f"{url}/health", timeout=5) as r:
                    if r.status == 200:
                        ready = True
                        break
            except OSError:
                pass
            time.sleep(0.25)
        if not ready:
            print("ERROR: FastAPI service did not become ready.", file=sys.stderr)
            return 1

        max_prob_diff = 0.0
        max_conf_diff = 0.0
        rss = get_process_rss_mib(proc.pid)
        if rss is not None:
            peak_rss_mib = max(peak_rss_mib, rss)
        print(f"Initial FastAPI server RSS: {peak_rss_mib:.1f} MiB")
        print(f"Testing endpoint: {args.endpoint} | tolerance: {args.tolerance}")

        for rec in baseline["predictions"]:
            img_path = images_dir / rec["filename"]
            actual_hash = sha256_file(img_path)
            if actual_hash != rec["file_sha256"]:
                raise AssertionError(f"File SHA-256 mismatch for {rec['filename']}")

            res = post_file(f"{url}{args.endpoint}", img_path, api_key)
            rss = get_process_rss_mib(proc.pid)
            if rss is not None:
                peak_rss_mib = max(peak_rss_mib, rss)

            if res["class_names"] != expected_classes:
                raise AssertionError(f"Class order mismatch for {rec['filename']}: {res['class_names']}")
            if list(res["scores"].keys()) != expected_classes:
                raise AssertionError(f"Score key order mismatch for {rec['filename']}")
            if res["predicted_label"] != rec["predicted_label"]:
                raise AssertionError(
                    f"Label mismatch for {rec['filename']}: baseline={rec['predicted_label']} api={res['predicted_label']}"
                )
            conf_diff = abs(res["confidence"] - rec["confidence"])
            prob_diff = max(abs(res["scores"][c] - rec["scores"][c]) for c in expected_classes)
            max_conf_diff = max(max_conf_diff, conf_diff)
            max_prob_diff = max(max_prob_diff, prob_diff)

            if conf_diff > args.tolerance or prob_diff > args.tolerance:
                raise AssertionError(
                    f"Numerical mismatch for {rec['filename']}: conf_diff={conf_diff:.2e}, prob_diff={prob_diff:.2e}"
                )

            extra = ""
            if args.endpoint == "/gradcam":
                has_png = isinstance(res.get("heatmap_png_base64"), str) and len(res["heatmap_png_base64"]) > 100
                if not has_png:
                    raise AssertionError(f"Missing heatmap PNG for {rec['filename']}")
                extra = f" | heatmap_size={res.get('heatmap_size')}"
            print(
                f"  PASS {rec['filename']} | label={res['predicted_label']} "
                f"| conf_diff={conf_diff:.2e} | max_prob_diff={prob_diff:.2e}{extra}"
            )

        print(f"PARITY PASSED ({len(baseline['predictions'])}/{len(baseline['predictions'])} images)")
        print(f"Max confidence diff: {max_conf_diff:.2e} | Max probability diff: {max_prob_diff:.2e}")
        print(f"Observed FastAPI RSS (macOS arm64): {peak_rss_mib:.1f} MiB")
        return 0
    finally:
        proc.terminate()
        try:
            proc.wait(timeout=5)
        except subprocess.TimeoutExpired:
            proc.kill()
        _ = resource.getrusage(resource.RUSAGE_SELF)


if __name__ == "__main__":
    raise SystemExit(main())
