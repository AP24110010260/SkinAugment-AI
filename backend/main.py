import base64
from io import BytesIO

from fastapi import FastAPI, UploadFile, File, Form, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from PIL import Image

from augmentation import generate_augmentations_with_labels
from model import load_model, predict_image

app = FastAPI(
    title="SkinAugment AI API",
    description="Image augmentation and classification backend"
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=[
        "http://localhost:5173",
        "https://skinaugment-ai-1.onrender.com",
    ],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

trained_model = None

def get_model():
    global trained_model
    if trained_model is None:
        trained_model = load_model()
    return trained_model

def image_to_base64(image):
    buffer = BytesIO()
    image.save(buffer, format="JPEG", quality=95)
    encoded = base64.b64encode(buffer.getvalue()).decode("utf-8")
    return f"data:image/jpeg;base64,{encoded}"

@app.get("/")
def home():
    return {"message": "SkinAugment AI backend is running"}

@app.get("/api/health")
def health():
    model = get_model()
    return {
        "backend": "online",
        "model": "EfficientNet-B0",
        "model_loaded": model is not None
    }

@app.post("/api/process")
async def process_image(
    file: UploadFile = File(...),
    count: int = Form(5)
):
    if file.content_type not in ["image/jpeg", "image/png", "image/jpg"]:
        raise HTTPException(400, "Please upload a JPG or PNG image.")

    if count < 1 or count > 10:
        raise HTTPException(400, "Variation count must be between 1 and 10.")

    try:
        contents = await file.read()

        if len(contents) > 10 * 1024 * 1024:
            raise HTTPException(413, "Image size must be below 10 MB.")

        original = Image.open(BytesIO(contents)).convert("RGB")

        variations, variation_labels = generate_augmentations_with_labels(original, count)

        results = [
            image_to_base64(image)
            for image in variations
        ]

        model = get_model()

        prediction = None

        if model is not None:
            label, confidence, scores = predict_image(model, original)
            prediction = {
                "label": label,
                "confidence": confidence,
                "scores": scores
            }

        return {
            "success": True,
            "original": image_to_base64(original),
            "variations": results,
            "variation_labels": variation_labels,
            "prediction": prediction,
            "model_loaded": model is not None
        }

    except HTTPException:
        raise
    except Exception as error:
        raise HTTPException(500, str(error))
