# Build from the repository root so model.py and the existing checkpoint are reused cleanly:
#   docker build -f inference_service/Dockerfile -t skinaugment-inference .
FROM python:3.13-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1 \
    PORT=8000 \
    MODEL_PATH=/app/models/efficientnet_b0_phase4_best.pth \
    TORCH_NUM_THREADS=2

WORKDIR /app

# Install CPU-only PyTorch wheels first to minimize image size and memory overhead.
RUN pip install --upgrade pip \
    && pip install --index-url https://download.pytorch.org/whl/cpu \
       torch==2.15.0 torchvision==0.29.2 \
    && pip install \
       fastapi==0.165.0 \
       uvicorn==0.55.0 \
       python-multipart==0.0.34 \
       pillow==13.0.0 \
       numpy==2.5.5

# Run as non-root user for container hardening.
RUN useradd --create-home --shell /usr/sbin/nologin appuser

COPY model.py /app/model.py
COPY augmentation.py /app/augmentation.py
COPY models/efficientnet_b0_phase4_best.pth /app/models/efficientnet_b0_phase4_best.pth
COPY inference_service /app/inference_service

RUN chown -R appuser:appuser /app
USER appuser

EXPOSE 8000

CMD ["sh", "-c", "uvicorn inference_service.main:app --host 0.0.0.0 --port ${PORT:-8000} --workers 1"]
