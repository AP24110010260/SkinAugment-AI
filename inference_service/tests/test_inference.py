"""Automated security, validation, and health tests for inference_service.

Uses stdlib urllib + a real local uvicorn server process (so no extra test
dependencies like httpx or pytest are required).
"""

from __future__ import annotations

import base64
import json
import os
import secrets
import socket
import subprocess
import sys
import time
import unittest
import urllib.error
import urllib.request
from io import BytesIO
from pathlib import Path

from PIL import Image

REPO_ROOT = Path(__file__).resolve().parent.parent.parent


def find_free_port() -> int:
    with socket.socket(socket.AF_INET, socket.SOCK_STREAM) as s:
        s.bind(("127.0.0.1", 0))
        return int(s.getsockname()[1])


def make_multipart(field: str, filename: str, content_type: str, data: bytes) -> tuple[bytes, str]:
    boundary = f"----SkinAugmentBoundary{secrets.token_hex(8)}"
    body = (
        f"--{boundary}\r\n"
        f'Content-Disposition: form-data; name="{field}"; filename="{filename}"\r\n'
        f"Content-Type: {content_type}\r\n\r\n"
    ).encode("utf-8") + data + f"\r\n--{boundary}--\r\n".encode("utf-8")
    return body, f"multipart/form-data; boundary={boundary}"


def post_multipart(url: str, body: bytes, content_type: str, headers: dict[str, str] | None = None) -> tuple[int, dict, dict]:
    req_headers = {"Content-Type": content_type}
    if headers:
        req_headers.update(headers)
    req = urllib.request.Request(url, data=body, headers=req_headers, method="POST")
    try:
        with urllib.request.urlopen(req, timeout=30) as resp:
            return resp.status, json.loads(resp.read().decode("utf-8")), dict(resp.headers)
    except urllib.error.HTTPError as err:
        raw = err.read().decode("utf-8", errors="replace")
        try:
            payload = json.loads(raw)
        except json.JSONDecodeError:
            payload = {"raw": raw}
        return err.code, payload, dict(err.headers)


def get_json(url: str) -> tuple[int, dict]:
    req = urllib.request.Request(url, method="GET")
    try:
        with urllib.request.urlopen(req, timeout=15) as resp:
            return resp.status, json.loads(resp.read().decode("utf-8"))
    except urllib.error.HTTPError as err:
        return err.code, json.loads(err.read().decode("utf-8"))


def make_image_bytes(fmt: str, size: tuple[int, int] = (224, 224), mode: str = "RGB") -> bytes:
    buf = BytesIO()
    color = (120, 120, 120, 255) if mode == "RGBA" else (120, 120, 120)
    Image.new(mode, size, color).save(buf, format=fmt)
    return buf.getvalue()


class InferenceServiceTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        cls.api_key = secrets.token_urlsafe(32)
        cls.port = find_free_port()
        cls.base_url = f"http://127.0.0.1:{cls.port}"
        env = os.environ.copy()
        env["INFERENCE_API_KEY"] = cls.api_key
        env["MAX_UPLOAD_BYTES"] = str(2 * 1024 * 1024)  # 2 MiB for fast oversized upload test
        env["MAX_IMAGE_DIMENSION"] = "4096"
        env["MODEL_PATH"] = str(REPO_ROOT / "models" / "efficientnet_b0_phase4_best.pth")
        cls.proc = subprocess.Popen(
            [
                sys.executable,
                "-m",
                "uvicorn",
                "inference_service.main:app",
                "--host",
                "127.0.0.1",
                "--port",
                str(cls.port),
            ],
            cwd=REPO_ROOT,
            env=env,
            stdout=subprocess.PIPE,
            stderr=subprocess.STDOUT,
            text=True,
        )
        for _ in range(60):
            try:
                status, data = get_json(f"{cls.base_url}/health")
                if status == 200 and data.get("model_loaded"):
                    return
            except OSError:
                pass
            time.sleep(0.25)
        cls.tearDownClass()
        raise RuntimeError("Inference service failed to start in time.")

    @classmethod
    def tearDownClass(cls) -> None:
        if hasattr(cls, "proc") and cls.proc.poll() is None:
            cls.proc.terminate()
            try:
                cls.proc.wait(timeout=5)
            except subprocess.TimeoutExpired:
                cls.proc.kill()
        if hasattr(cls, "proc") and cls.proc.stdout is not None:
            cls.proc.stdout.close()

    def test_health_ready(self) -> None:
        status, data = get_json(f"{self.base_url}/health")
        self.assertEqual(status, 200)
        self.assertEqual(data["status"], "ok")
        self.assertTrue(data["model_loaded"])
        self.assertTrue(data["auth_configured"])
        self.assertEqual(
            data["class_names"],
            ["acne", "blackheads", "dark spots", "pores", "wrinkles"],
        )

    def test_predict_requires_api_key(self) -> None:
        img = make_image_bytes("JPEG")
        body, ctype = make_multipart("file", "t.jpg", "image/jpeg", img)
        status, _, _ = post_multipart(f"{self.base_url}/predict", body, ctype)
        self.assertEqual(status, 401)

        status, _, _ = post_multipart(
            f"{self.base_url}/predict", body, ctype, {"X-API-Key": "wrong-key"}
        )
        self.assertEqual(status, 401)

    def test_predict_valid_jpeg_and_png_no_cors(self) -> None:
        for ext, fmt, mime, mode in [
            ("jpg", "JPEG", "image/jpeg", "RGB"),
            ("png", "PNG", "image/png", "RGBA"),
        ]:
            body, ctype = make_multipart(
                "file", f"sample.{ext}", mime, make_image_bytes(fmt, mode=mode)
            )
            status, data, headers = post_multipart(
                f"{self.base_url}/predict",
                body,
                ctype,
                {"X-API-Key": self.api_key, "Origin": "https://evil.example"},
            )
            self.assertEqual(status, 200)
            self.assertNotIn("access-control-allow-origin", {k.lower() for k in headers})
            expected = ["acne", "blackheads", "dark spots", "pores", "wrinkles"]
            self.assertEqual(data["class_names"], expected)
            self.assertEqual(list(data["scores"].keys()), expected)
            self.assertIn(data["predicted_label"], expected)
            self.assertAlmostEqual(sum(data["scores"].values()), 1.0, places=5)
            self.assertIn("not provide medical diagnosis", data["disclaimer"])

    def test_rejects_invalid_mime_type(self) -> None:
        body, ctype = make_multipart("file", "evil.txt", "text/plain", b"hello")
        status, _, _ = post_multipart(
            f"{self.base_url}/predict", body, ctype, {"X-API-Key": self.api_key}
        )
        self.assertEqual(status, 400)

    def test_rejects_spoofed_jpeg_bytes(self) -> None:
        body, ctype = make_multipart(
            "file", "fake.jpg", "image/jpeg", b"not actually a jpeg file"
        )
        status, data, _ = post_multipart(
            f"{self.base_url}/predict", body, ctype, {"X-API-Key": self.api_key}
        )
        self.assertEqual(status, 400)
        self.assertNotIn("Traceback", json.dumps(data))

    def test_rejects_gif_renamed_as_png(self) -> None:
        gif_bytes = make_image_bytes("GIF", mode="RGB")
        body, ctype = make_multipart("file", "fake.png", "image/png", gif_bytes)
        status, _, _ = post_multipart(
            f"{self.base_url}/predict", body, ctype, {"X-API-Key": self.api_key}
        )
        self.assertEqual(status, 400)

    def test_rejects_empty_file(self) -> None:
        body, ctype = make_multipart("file", "empty.jpg", "image/jpeg", b"")
        status, _, _ = post_multipart(
            f"{self.base_url}/predict", body, ctype, {"X-API-Key": self.api_key}
        )
        self.assertEqual(status, 400)

    def test_rejects_oversized_upload(self) -> None:
        big = b"A" * (2 * 1024 * 1024 + 1024)
        body, ctype = make_multipart("file", "big.jpg", "image/jpeg", big)
        status, _, _ = post_multipart(
            f"{self.base_url}/predict", body, ctype, {"X-API-Key": self.api_key}
        )
        self.assertEqual(status, 413)

    def test_rejects_excessive_dimensions(self) -> None:
        huge = make_image_bytes("PNG", size=(5000, 100), mode="RGB")
        body, ctype = make_multipart("file", "wide.png", "image/png", huge)
        status, _, _ = post_multipart(
            f"{self.base_url}/predict", body, ctype, {"X-API-Key": self.api_key}
        )
        self.assertEqual(status, 400)

    def test_gradcam_requires_api_key_and_returns_valid_png(self) -> None:
        img = make_image_bytes("JPEG", size=(400, 300), mode="RGB")
        body, ctype = make_multipart("file", "cam.jpg", "image/jpeg", img)
        status, _, _ = post_multipart(f"{self.base_url}/gradcam", body, ctype)
        self.assertEqual(status, 401)

        status, data, _ = post_multipart(
            f"{self.base_url}/gradcam", body, ctype, {"X-API-Key": self.api_key}
        )
        self.assertEqual(status, 200)
        png_bytes = base64.b64decode(data["heatmap_png_base64"])
        with Image.open(BytesIO(png_bytes)) as overlay:
            self.assertEqual(overlay.format, "PNG")
            self.assertEqual(list(overlay.size), data["heatmap_size"])
            self.assertEqual(overlay.size, (400, 300))
        raw_png_bytes = base64.b64decode(data["raw_heatmap_png_base64"])
        with Image.open(BytesIO(raw_png_bytes)) as raw_hm:
            self.assertEqual(raw_hm.format, "PNG")
            self.assertEqual(raw_hm.size, (400, 300))
        self.assertEqual(data["target_layer"], "features.8")
        self.assertEqual(data["original_size"], [400, 300])
        self.assertIn("not a medical explanation", data["heatmap_explanation"])

    def test_augment_requires_api_key_bounds_exif_and_size_cap(self) -> None:
        # Build a 1200x600 JPEG with EXIF Orientation=6 (rotate 90 CW -> 600x1200 upright).
        buf = BytesIO()
        img = Image.new("RGB", (1200, 600), (140, 110, 95))
        exif = img.getexif()
        exif[0x0112] = 6  # Orientation: 90 CW
        img.save(buf, format="JPEG", exif=exif.tobytes())
        exif_bytes = buf.getvalue()

        # Unauthorized call rejected
        body, ctype = make_multipart("file", "phone.jpg", "image/jpeg", exif_bytes)
        status, _, _ = post_multipart(f"{self.base_url}/augment", body, ctype)
        self.assertEqual(status, 401)

        # Out-of-range count rejected (count=9 > 8)
        boundary = f"----AugBoundary{secrets.token_hex(8)}"
        bad_count_body = (
            f"--{boundary}\r\n"
            f'Content-Disposition: form-data; name="count"\r\n\r\n9\r\n'
            f"--{boundary}\r\n"
            f'Content-Disposition: form-data; name="file"; filename="phone.jpg"\r\n'
            f"Content-Type: image/jpeg\r\n\r\n"
        ).encode("utf-8") + exif_bytes + f"\r\n--{boundary}--\r\n".encode("utf-8")
        status, _, _ = post_multipart(
            f"{self.base_url}/augment",
            bad_count_body,
            f"multipart/form-data; boundary={boundary}",
            {"X-API-Key": self.api_key},
        )
        self.assertEqual(status, 400)

        # Valid count=8 call applies EXIF transpose and caps longest side to 640 px.
        boundary2 = f"----AugBoundary{secrets.token_hex(8)}"
        ok_body = (
            f"--{boundary2}\r\n"
            f'Content-Disposition: form-data; name="count"\r\n\r\n8\r\n'
            f"--{boundary2}\r\n"
            f'Content-Disposition: form-data; name="file"; filename="phone.jpg"\r\n'
            f"Content-Type: image/jpeg\r\n\r\n"
        ).encode("utf-8") + exif_bytes + f"\r\n--{boundary2}--\r\n".encode("utf-8")
        status, data, _ = post_multipart(
            f"{self.base_url}/augment",
            ok_body,
            f"multipart/form-data; boundary={boundary2}",
            {"X-API-Key": self.api_key},
        )
        self.assertEqual(status, 200)
        self.assertEqual(data["original_size"], [600, 1200])
        self.assertEqual(data["output_size"], [320, 640])
        self.assertEqual(len(data["variations"]), 8)
        for idx, var in enumerate(data["variations"], start=1):
            self.assertEqual(var["index"], idx)
            self.assertTrue(len(var["labels"]) >= 5)
            self.assertTrue(any(l.startswith("Rotation ") for l in var["labels"]))
            with Image.open(BytesIO(base64.b64decode(var["image_base64"]))) as v_img:
                self.assertEqual(v_img.size, (320, 640))
        # Total response stays compact even for 8 variations (< 2 MiB JSON)
        self.assertLess(len(json.dumps(data)), 2 * 1024 * 1024)

    def test_fail_closed_when_api_key_unset(self) -> None:
        port = find_free_port()
        env = os.environ.copy()
        env.pop("INFERENCE_API_KEY", None)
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
        try:
            url = f"http://127.0.0.1:{port}"
            ready = False
            for _ in range(60):
                try:
                    status, data = get_json(f"{url}/health")
                    if status == 200:
                        self.assertEqual(data["status"], "degraded")
                        self.assertFalse(data["auth_configured"])
                        ready = True
                        break
                except OSError:
                    pass
                time.sleep(0.25)
            self.assertTrue(ready)

            body, ctype = make_multipart("file", "t.jpg", "image/jpeg", make_image_bytes("JPEG"))
            status, _, _ = post_multipart(f"{url}/predict", body, ctype, {"X-API-Key": "anything"})
            self.assertEqual(status, 503)
        finally:
            proc.terminate()
            proc.wait(timeout=5)
            if proc.stdout is not None:
                proc.stdout.close()


if __name__ == "__main__":
    unittest.main(verbosity=2)
