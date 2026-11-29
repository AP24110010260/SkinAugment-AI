import random
import numpy as np
from PIL import Image, ImageEnhance, ImageFilter

def generate_augmentations_with_labels(image, count=5):
    image = image.convert("RGB")
    results = []
    labels = []

    for _ in range(count):
        augmented = image.copy()
        applied = []

        angle = random.uniform(-7, 7)
        augmented = augmented.rotate(
            angle,
            resample=Image.Resampling.BICUBIC,
            expand=False,
            fillcolor=(235, 235, 235)
        )
        applied.append(f"Rotation {angle:+.1f}°")

        brightness = random.uniform(0.82, 1.18)
        augmented = ImageEnhance.Brightness(augmented).enhance(brightness)
        applied.append(f"Brightness {brightness:.2f}x")

        contrast = random.uniform(0.88, 1.12)
        augmented = ImageEnhance.Contrast(augmented).enhance(contrast)
        applied.append(f"Contrast {contrast:.2f}x")

        color = random.uniform(0.90, 1.10)
        augmented = ImageEnhance.Color(augmented).enhance(color)
        applied.append(f"Colour {color:.2f}x")

        sharpness = random.uniform(0.90, 1.15)
        augmented = ImageEnhance.Sharpness(augmented).enhance(sharpness)
        applied.append(f"Sharpness {sharpness:.2f}x")

        if random.random() < 0.25:
            blur_radius = random.uniform(0.2, 0.6)
            augmented = augmented.filter(
                ImageFilter.GaussianBlur(radius=blur_radius)
            )
            applied.append(f"Gaussian blur {blur_radius:.2f}")

        if random.random() < 0.30:
            array = np.asarray(augmented).astype(np.float32)
            noise = np.random.normal(0, 2.0, array.shape)
            array = np.clip(array + noise, 0, 255).astype(np.uint8)
            augmented = Image.fromarray(array)
            applied.append("Sensor noise")

        results.append(augmented)
        labels.append(applied)

    return results, labels


def generate_augmentations(image, count=5):
    results, _ = generate_augmentations_with_labels(image, count)
    return results
