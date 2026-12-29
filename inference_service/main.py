"""Protected FastAPI inference service for SkinAugment AI Pro.

Reuses the existing model.py architecture, class order, and preprocessing
without modifying the original Streamlit app or model weights.

Security:
- Intended to be called ONLY by Serverpod (no CORS middleware).
- Requires INFERENCE_API_KEY env var and matching X-API-Key header
  checked with hmac.compare_digest. Fails closed if unconfigured.
- Validates MIME hint, actual decoded image format (JPEG/PNG), streaming
  byte size limit, pixel count limit (decompression-bomb protection),
  and image integrity.
- Never logs or returns secrets, image bytes, or internal exception details.
"""

from __future__ import annotations

import hmac
import logging
import os
import sys
import threading
from contextlib import asynccontextmanager
from io import BytesIO
from pathlib import Path
from typing import Any

import torch
from fastapi import Depends, FastAPI, File, Header, HTTPException, UploadFile
from fastapi.responses import JSONResponse
from PIL import Image, UnidentifiedImageError

from inference_service.gradcam import generate_gradcam

REPO_ROOT = Path(__file__).resolve().parent.parent
if str(REPO_ROOT) not in sys.path:
    sys.path.insert(0, str(REPO_ROOT))

import model as existing_model  # noqa: E402

logger = logging.getLogger("skinaugment.inference")
logging.basicConfig(level=logging.INFO, format="%(asctime)s %(levelname)s %(name)s: %(message)s")

# Configuration (all secrets come from environment variables only)
DEFAULT_MODEL_PATH = REPO_ROOT / "models" / "efficientnet_b0_phase4_best.pth"
MAX_UPLOAD_BYTES = int(os.environ.get("MAX_UPLOAD_BYTES", str(10 * 1024 * 1024)))
MAX_IMAGE_PIXELS = int(os.environ.get("MAX_IMAGE_PIXELS", "40000000"))
MAX_IMAGE_DIMENSION = int(os.environ.get("MAX_IMAGE_DIMENSION", "8192"))
TORCH_NUM_THREADS = int(os.environ.get("TORCH_NUM_THREADS", "2"))

ALLOWED_MIME_TYPES = {"image/jpeg", "image/jpg", "image/png"}
ALLOWED_IMAGE_FORMATS = {"JPEG", "PNG"}
READ_CHUNK_SIZE = 64 * 1024

Image.MAX_IMAGE_PIXELS = MAX_IMAGE_PIXELS


class InferenceState:
    def __init__(self) -> None:
        self.model: torch.nn.Module | None = None
        self.model_path: Path = Path(os.environ.get("MODEL_PATH", str(DEFAULT_MODEL_PATH))).resolve()
        self.device: torch.device = existing_model.DEVICE
        self.lock = threading.Lock()

    def load(self) -> None:
        if TORCH_NUM_THREADS > 0:
            try:
                torch.set_num_threads(TORCH_NUM_THREADS)
            except RuntimeError:
                pass

        if not self.model_path.is_file():
            logger.error("Model checkpoint not found at configured MODEL_PATH.")
            self.model = None
            return

        try:
            checkpoint = torch.load(self.model_path, map_location=self.device, weights_only=False)
            if isinstance(checkpoint, dict):
                ckpt_classes = checkpoint.get("classes")
                if ckpt_classes is not None and list(ckpt_classes) != list(existing_model.CLASS_NAMES):
                    logger.error("Checkpoint class list does not match model.CLASS_NAMES.")
                    self.model = None
                    return
                state = checkpoint.get("model_state_dict", checkpoint.get("state_dict", checkpoint))
            else:
                state = checkpoint

            state = {k.removeprefix("module."): v for k, v in state.items()}
            net = existing_model.build_model()
            net.load_state_dict(state, strict=True)
            net.to(self.device)
            net.eval()
            self.model = net
            logger.info("Loaded EfficientNet-B0 checkpoint on device=%s.", self.device)
        except Exception:
            logger.exception("Failed to load model checkpoint.")
            self.model = None


state = InferenceState()


def get_expected_api_key() -> str:
    return os.environ.get("INFERENCE_API_KEY", "").strip()


def require_api_key(x_api_key: str | None = Header(default=None, alias="X-API-Key")) -> None:
    expected = get_expected_api_key()
    if not expected:
        raise HTTPException(
            status_code=503,
            detail="Inference service authentication is not configured.",
        )
    if not x_api_key or not hmac.compare_digest(
        x_api_key.encode("utf-8"), expected.encode("utf-8")
    ):
        raise HTTPException(status_code=401, detail="Unauthorized.")


async def read_upload_limited(file: UploadFile, max_bytes: int) -> bytes:
    """Read an uploaded file in chunks while enforcing max_bytes."""
    chunks: list[bytes] = []
    total = 0
    while True:
        chunk = await file.read(READ_CHUNK_SIZE)
        if not chunk:
            break
        total += len(chunk)
        if total > max_bytes:
            raise HTTPException(
                status_code=413,
                detail=f"Image exceeds maximum allowed size of {max_bytes // (1024 * 1024)} MB.",
            )
        chunks.append(chunk)
    if total == 0:
        raise HTTPException(status_code=400, detail="Uploaded file is empty.")
    return b"".join(chunks)


def decode_and_validate_image(raw_bytes: bytes, content_type: str | None) -> Image.Image:
    """Validate MIME hint, actual image format, dimensions, and integrity."""
    if content_type is not None:
        normalized_mime = content_type.split(";", 1)[0].strip().lower()
        if normalized_mime and normalized_mime not in ALLOWED_MIME_TYPES:
            raise HTTPException(
                status_code=400,
                detail="Unsupported file type. Please upload a JPG or PNG image.",
            )

    # First pass: verify file signature & container integrity without full pixel decode.
    try:
        with Image.open(BytesIO(raw_bytes)) as probe:
            fmt = (probe.format or "").upper()
            width, height = probe.size
            if fmt not in ALLOWED_IMAGE_FORMATS:
                raise HTTPException(
                    status_code=400,
                    detail="Invalid image format. Only JPEG and PNG images are allowed.",
                )
            if width <= 0 or height <= 0:
                raise HTTPException(status_code=400, detail="Invalid image dimensions.")
            if width > MAX_IMAGE_DIMENSION or height > MAX_IMAGE_DIMENSION:
                raise HTTPException(
                    status_code=400,
                    detail=f"Image dimensions exceed {MAX_IMAGE_DIMENSION}px limit.",
                )
            if width * height > MAX_IMAGE_PIXELS:
                raise HTTPException(
                    status_code=400,
                    detail="Image resolution exceeds maximum allowed pixel count.",
                )
            probe.verify()
    except HTTPException:
        raise
    except Image.DecompressionBombError:
        raise HTTPException(
            status_code=400,
            detail="Image resolution exceeds maximum allowed pixel count.",
        )
    except (UnidentifiedImageError, OSError, ValueError):
        raise HTTPException(
            status_code=400,
            detail="Corrupted or unreadable image file.",
        )

    # Second pass: decode pixels fully into memory (no exif_transpose to match model.py/Streamlit).
    try:
        with Image.open(BytesIO(raw_bytes)) as img:
            img.load()
            # Keep original mode conversion inside model.predict_image (.convert("RGB"))
            return img.copy()
    except Image.DecompressionBombError:
        raise HTTPException(
            status_code=400,
            detail="Image resolution exceeds maximum allowed pixel count.",
        )
    except (UnidentifiedImageError, OSError, ValueError):
        raise HTTPException(
            status_code=400,
            detail="Corrupted or unreadable image file.",
        )


def ensure_model_loaded() -> torch.nn.Module:
    if state.model is None:
        raise HTTPException(
            status_code=503,
            detail="Model is currently unavailable.",
        )
    return state.model


def format_prediction_response(label: str, confidence: float, scores: dict[str, float]) -> dict[str, Any]:
    ordered_scores = {name: float(scores[name]) for name in existing_model.CLASS_NAMES}
    return {
        "model": "EfficientNet-B0",
        "class_names": list(existing_model.CLASS_NAMES),
        "predicted_label": label,
        "confidence": float(confidence),
        "scores": ordered_scores,
        "disclaimer": (
            "SkinAugment AI is an image classification and research tool. "
            "It does not provide medical diagnosis or treatment recommendations."
        ),
    }


@asynccontextmanager
async def lifespan(_app: FastAPI):
    state.load()
    yield


app = FastAPI(
    title="SkinAugment AI Inference Service",
    description="Internal protected inference API for EfficientNet-B0.",
    version="1.0.0",
    lifespan=lifespan,
    docs_url=None,
    redoc_url=None,
    openapi_url=None,
)


@app.get("/health")
def health() -> JSONResponse:
    ready = state.model is not None
    auth_configured = bool(get_expected_api_key())
    payload = {
        "status": "ok" if (ready and auth_configured) else "degraded",
        "model": "EfficientNet-B0",
        "model_loaded": ready,
        "auth_configured": auth_configured,
        "class_names": list(existing_model.CLASS_NAMES),
    }
    return JSONResponse(status_code=200 if ready else 503, content=payload)


@app.post("/predict", dependencies=[Depends(require_api_key)])
async def predict(file: UploadFile = File(...)) -> dict[str, Any]:
    net = ensure_model_loaded()
    raw_bytes = await read_upload_limited(file, MAX_UPLOAD_BYTES)
    image = decode_and_validate_image(raw_bytes, file.content_type)

    try:
        with state.lock:
            label, confidence, scores = existing_model.predict_image(net, image)
    except Exception:
        logger.exception("Prediction failed.")
        raise HTTPException(status_code=500, detail="Inference failed.")

    return format_prediction_response(label, confidence, scores)


@app.post("/gradcam", dependencies=[Depends(require_api_key)])
async def gradcam(file: UploadFile = File(...)) -> dict[str, Any]:
    net = ensure_model_loaded()
    raw_bytes = await read_upload_limited(file, MAX_UPLOAD_BYTES)
    image = decode_and_validate_image(raw_bytes, file.content_type)

    try:
        with state.lock:
            result = generate_gradcam(net, image)
    except Exception:
        logger.exception("Grad-CAM generation failed.")
        raise HTTPException(status_code=500, detail="Grad-CAM generation failed.")

    response = format_prediction_response(
        result["label"], result["confidence"], result["scores"]
    )
    response.update(
        {
            "target_layer": result["target_layer"],
            "target_class_index": result["target_class_index"],
            "original_size": result["original_size"],
            "heatmap_size": result["heatmap_size"],
            "heatmap_png_base64": result["heatmap_png_base64"],
            "raw_heatmap_png_base64": result["raw_heatmap_png_base64"],
            "heatmap_explanation": result["heatmap_explanation"],
        }
    )
    return response
