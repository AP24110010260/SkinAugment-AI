"""Genuine Grad-CAM computation for the existing EfficientNet-B0 model.

Computes gradients with respect to the final convolutional block output
(model.features[-1], state-dict prefix features.8, output shape (1, 1280, 7, 7))
without modifying model weights, preprocessing, or class order.

Pure NumPy + PyTorch + Pillow (no OpenCV or Matplotlib needed, keeping RAM low).

Note: Grad-CAM highlights image regions that influenced the model's prediction.
It is NOT a medical explanation or diagnostic localization.
"""

from __future__ import annotations

import base64
from io import BytesIO
from typing import Any

import numpy as np
import torch
import torch.nn.functional as F
from PIL import Image
from torchvision import transforms

import model as existing_model

# Exact preprocessing pipeline from model.py (no exif_transpose).
_PREPROCESS = transforms.Compose([
    transforms.Resize((224, 224)),
    transforms.ToTensor(),
    transforms.Normalize([0.485, 0.456, 0.406], [0.229, 0.224, 0.225]),
])


def _jet_colormap(normalized_map: np.ndarray) -> np.ndarray:
    """Map [0, 1] float32 2D array to RGB uint8 using a smooth Jet-style palette."""
    v = np.clip(normalized_map, 0.0, 1.0)
    r = np.clip(1.5 - np.abs(4.0 * v - 3.0), 0.0, 1.0)
    g = np.clip(1.5 - np.abs(4.0 * v - 2.0), 0.0, 1.0)
    b = np.clip(1.5 - np.abs(4.0 * v - 1.0), 0.0, 1.0)
    return (np.stack([r, g, b], axis=-1) * 255.0).astype(np.uint8)


def _resize_for_display(image: Image.Image, max_side: int) -> Image.Image:
    width, height = image.size
    longest = max(width, height)
    if longest <= max_side:
        return image
    scale = max_side / float(longest)
    new_size = (max(1, int(round(width * scale))), max(1, int(round(height * scale))))
    return image.resize(new_size, Image.Resampling.BILINEAR)


def _encode_png_base64(image: Image.Image) -> str:
    buf = BytesIO()
    image.save(buf, format="PNG", optimize=True)
    return base64.b64encode(buf.getvalue()).decode("ascii")


def generate_gradcam(
    net: torch.nn.Module,
    image: Image.Image,
    *,
    alpha: float = 0.45,
    max_display_side: int = 1024,
) -> dict[str, Any]:
    """Run forward + Grad-CAM backward pass for the predicted class.

    Returns exact prediction metadata plus base64-encoded PNG overlay and
    display-sized original size info.
    """
    rgb_image = image.convert("RGB")
    orig_w, orig_h = rgb_image.size
    device = next(net.parameters()).device

    tensor = _PREPROCESS(rgb_image).unsqueeze(0).to(device)

    was_training = net.training
    net.eval()
    try:
        with torch.enable_grad():
            # Equivalent to EfficientNet._forward_impl without relying on
            # backward hooks over SiLU(inplace=True).
            features = net.features(tensor)
            features.retain_grad()
            pooled = net.avgpool(features)
            flattened = torch.flatten(pooled, 1)
            logits = net.classifier(flattened)
            probabilities = torch.softmax(logits, dim=1)[0]

            target_idx = int(probabilities.argmax().item())
            target_score = logits[0, target_idx]

            net.zero_grad(set_to_none=True)
            target_score.backward()

            if features.grad is None:
                raise RuntimeError("Grad-CAM failed to capture gradients for features[-1].")

            gradients = features.grad.detach()
            activations = features.detach()
            weights = gradients.mean(dim=(2, 3), keepdim=True)
            cam = (weights * activations).sum(dim=1, keepdim=True)
            cam = F.relu(cam)

            cam_2d = cam[0, 0]
            cam_min = float(cam_2d.min().item())
            cam_max = float(cam_2d.max().item())
            if cam_max > cam_min:
                cam_norm = ((cam_2d - cam_min) / (cam_max - cam_min)).cpu().numpy()
            else:
                cam_norm = np.zeros((cam_2d.shape[0], cam_2d.shape[1]), dtype=np.float32)

            probs_detached = probabilities.detach().cpu()
            scores = {
                existing_model.CLASS_NAMES[i]: float(probs_detached[i].item())
                for i in range(len(existing_model.CLASS_NAMES))
            }
            label = existing_model.CLASS_NAMES[target_idx]
            confidence = float(probs_detached[target_idx].item())
    finally:
        net.zero_grad(set_to_none=True)
        if was_training:
            net.train()

    # Resize heatmap to match original aspect ratio (display capped at max_display_side).
    display_orig = _resize_for_display(rgb_image, max_display_side)
    disp_w, disp_h = display_orig.size

    heatmap_gray = Image.fromarray((np.clip(cam_norm, 0.0, 1.0) * 255.0).astype(np.uint8), mode="L")
    heatmap_resized = np.asarray(
        heatmap_gray.resize((disp_w, disp_h), Image.Resampling.BILINEAR),
        dtype=np.float32,
    ) / 255.0
    color_map_u8 = _jet_colormap(heatmap_resized)
    color_map = color_map_u8.astype(np.float32)
    orig_arr = np.asarray(display_orig, dtype=np.float32)

    blended = np.clip((1.0 - alpha) * orig_arr + alpha * color_map, 0.0, 255.0).astype(np.uint8)
    overlay_img = Image.fromarray(blended, mode="RGB")
    raw_heatmap_img = Image.fromarray(color_map_u8, mode="RGB")

    return {
        "label": label,
        "confidence": confidence,
        "scores": scores,
        "target_layer": "features.8",
        "target_class_index": target_idx,
        "original_size": [orig_w, orig_h],
        "heatmap_size": [disp_w, disp_h],
        "heatmap_png_base64": _encode_png_base64(overlay_img),
        "raw_heatmap_png_base64": _encode_png_base64(raw_heatmap_img),
        "heatmap_explanation": (
            "Grad-CAM highlights image regions that most influenced the model's "
            "predicted class. Warmer colors indicate stronger model attention. "
            "This visualization is for research interpretability only and is not "
            "a medical explanation or diagnosis."
        ),
    }
