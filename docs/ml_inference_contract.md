# SkinAugment AI Pro — ML Inference Contract (Phase 1 Baseline)

Recorded from read-only repository and model verification on commit `ddb9c464b843775cbaaaa793bbe42285af4b347c` (branch `feat/skinaugment-pro`; `main` preserved untouched as rollback point).

> **Disclaimer:** SkinAugment AI is an image classification and research tool. It does not provide medical diagnosis or treatment recommendations.

## 1. Existing Model Artifact

| Property | Verified Value |
|---|---|
| Checkpoint path | `models/efficientnet_b0_phase4_best.pth` |
| File size | 16 MiB |
| SHA-256 checksum | `0c25ec953ecc8a259a6c12816eed73538956b2823f0c0f27599fc513c0234032` |
| Container type | Python `dict` |
| Top-level keys | `['model_state_dict', 'best_val_accuracy', 'epoch', 'classes']` |
| Saved `epoch` | `7` |
| Saved `best_val_accuracy` | `92.80373831775701` (%) |
| Reported test accuracy (from `README.md`) | `91.95%` (dataset: 9,455 original images) |
| State-dict tensor count | `360` |
| Has `module.` prefix | `False` |

The checkpoint must **not** be retrained, replaced, or modified. Re-check the SHA-256 checksum in Phase 8.

## 2. Architecture

Defined in `model.py` (`build_model()`):

- Backbone: `torchvision.models.efficientnet_b0(weights=None)`
- Classifier replacement: `model.classifier[1] = nn.Linear(1280, 5)` (`Linear(in_features=1280, out_features=5, bias=True)`)
- Total parameters: `4,013,953`
- Strict state-dict load (`strict=True`): `<All keys matched successfully>`
- Evaluation mode after `load_model()`: `model.training == False`
- Device in `model.py`: `cuda` if available, else `cpu` (verified `cpu` locally)

### Checkpoint Loading Rules (`model.py`)

1. If checkpoint is a `dict`, extract `checkpoint.get("model_state_dict", checkpoint.get("state_dict", checkpoint))`; otherwise use the checkpoint object directly.
2. Strip any leading `"module."` prefix from state-dict keys.
3. Load into `build_model()`, move to `DEVICE`, and call `model.eval()`.

**Verified path bug in existing `model.py`:** `Path("models/efficientnet_b0_phase4_best.pth")` is relative to the current working directory.
- `load_model()` from repo root → `True`
- `load_model()` from `backend/` → `False`

The new `inference_service/` in Phase 3 must resolve the checkpoint path reliably (environment variable / anchored path) and fail explicitly if loading fails rather than returning `prediction: null`.

## 3. Exact Class Order

Verified identical between `model.CLASS_NAMES` and `checkpoint['classes']`:

| Index | Class Label |
|---|---|
| 0 | `acne` |
| 1 | `blackheads` |
| 2 | `dark spots` |
| 3 | `pores` |
| 4 | `wrinkles` |

This order must be preserved everywhere (FastAPI JSON, Serverpod models/database, Flutter UI, Grad-CAM target index).

## 4. Exact Preprocessing & Inference Pipeline

Matches `model.predict_image(model, image)`:

1. `image.convert("RGB")` (no `ImageOps.exif_transpose` is performed in existing code — do **not** add it in the inference service, to maintain exact Streamlit parity).
2. `transforms.Resize((224, 224))` (verified defaults: `InterpolationMode.BILINEAR`, `antialias=True`).
3. `transforms.ToTensor()` (`float32`, range `[0, 1]`).
4. `transforms.Normalize([0.485, 0.456, 0.406], [0.229, 0.224, 0.225])`.
5. `.unsqueeze(0).to(DEVICE)` → shape `(1, 3, 224, 224)`, dtype `torch.float32`.
6. Forward pass under `torch.no_grad()` → logits shape `(1, 5)`.
7. `probabilities = torch.softmax(logits, dim=1)[0]`.
8. `index = probabilities.argmax().item()`.
9. Return:
   - `label`: `CLASS_NAMES[index]`
   - `confidence`: `float(probabilities[index])`
   - `scores`: `{CLASS_NAMES[i]: float(probabilities[i]) for i in range(5)}`

## 5. Grad-CAM Target Layer (For Phase 7 Reference)

- `model.features[-1]` (state-dict prefix `features.8`), type `Conv2dNormActivation`:
  - `0`: `Conv2d(320, 1280, kernel_size=(1, 1), stride=(1, 1), bias=False)`
  - `1`: `BatchNorm2d(1280, eps=1e-05, momentum=0.1, affine=True, bias=True, track_running_stats=True)`
  - `2`: `SiLU(inplace=True)`
- Verified output tensor shape for `(1, 3, 224, 224)` input: `(1, 1280, 7, 7)`.
- **Implementation note:** `features[-1][2]` has `inplace=True`. Avoid gradient hook errors in Phase 7 by cloning or registering the hook directly on the activation tensor (or capturing pre-`SiLU` activations / temporarily handling inplace safely) without changing weights or forward outputs.

## 6. Verified Local Runtime Baseline

| Item | Verified Value |
|---|---|
| Host OS / arch / RAM | macOS `arm64`, 16 GiB RAM |
| Python (`.venv`) | `3.13.14` |
| `torch` / `torchvision` | `2.15.0` / `0.29.2` (`cuda_available: False`) |
| `pillow` / `numpy` | `13.0.0` / `2.5.5` |
| `fastapi` / `uvicorn` / `python-multipart` | `0.165.0` / `0.55.0` / `0.0.34` |
| `pydantic` / `scikit-learn` | `2.14.4` / `1.9.1` |
| `streamlit` in `.venv` | **Not installed** |
| Peak RSS (model load + 1 forward pass, no FastAPI/Grad-CAM) | `337.0 MiB` (macOS `arm64`) |

> Note: A single in-memory solid gray `320×240` image was used purely as a **pipeline smoke check** (confirming determinism, exact key order, and softmax sum `0.99999999`). It is **not** model accuracy evidence and is not a skincare prediction.

## 7. Known Gaps & Items Before Phase 2

1. Untracked local backup files present in working tree: `backend/main.py.backup` (2,612 bytes) and `frontend/src/App.jsx.backup` (15,100 bytes). Not modified or deleted.
2. `streamlit` is not installed in `.venv` (needed only if running `app.py` interactively; baseline parity can call `model.predict_image` directly, or Streamlit can be installed in `.venv` if desired).
3. `.gitignore` does not yet list Serverpod secret files (`config/passwords.yaml`, `.scloud/`) or local private test-image directories.
4. No real local skincare test images (3–5 representative, consented/licensed JPG/PNG images stored **outside** the repo) are confirmed yet for baseline prediction recording and Phase 3 parity testing.
5. `flutter`, `dart`, `serverpod` CLI, and `docker`/`colima`/`podman` are not yet installed.

## 8. Evaluation Provenance & Data-Leakage Audit (Commit 5)

**Result: Cannot verify `91.95%` test accuracy — and train/test leakage cannot be ruled out — from this repository alone.**

### What Was Searched
- All tracked files across the entire repository (`git ls-files`)
- Complete Git history back to initial commit `47cd4c7` (`git log --all --name-only`)
- Local untracked/ignored files inside the repository (excluding `.git/`, `.venv/`, `node_modules/`, and build caches)
- Checkpoint metadata inside `models/efficientnet_b0_phase4_best.pth`

### What Was Found
- `evaluation.py`: 8-line helper wrapping `sklearn.metrics.accuracy_score`, `classification_report`, and `confusion_matrix` (never called by any file in the repo).
- `augmentation.py`: standalone augmentation generator used at app runtime.
- `models/efficientnet_b0_phase4_best.pth` (SHA-256 unchanged: `0c25ec953ecc8a259a6c12816eed73538956b2823f0c0f27599fc513c0234032`): stores only `model_state_dict`, `epoch` (`7`), `best_val_accuracy` (`92.80373831775701`), and `classes`. It contains **no test-set accuracy, confusion matrix, dataset hash, or split manifest**.
- `README.md` prose reports: `9,455` cleaned original images, duplicate removal and group-aware splitting, augmentation applied only to training data, `91.95%` test accuracy (+`2.01` percentage points over the original model).

### What Is Missing
- **No** training script or notebook (`.ipynb` / `.py`)
- **No** dataset or image folder
- **No** duplicate-removal / near-duplicate-detection script
- **No** group-aware train/val/test split script or manifest (`.csv`, `.json`, `.parquet`, etc.)
- **No** saved test-set predictions, confusion matrix, or classification report

### Honest Conclusion & Next Steps
- We **cannot confirm** how `91.95%` was computed or whether exact duplicates, near-duplicates, or augmented copies of the same source photo appeared in both train and test sets.
- Neither the model weights nor the reported `91.95%` figure in `README.md` / UI were altered.
- Before claiming `91.95%` is verified or leakage-free to hackathon judges, recover the original training/split notebook outside this repo and run an explicit duplicate/perceptual-hash overlap check between train, validation, and test splits (or disclose plainly that `91.95%` comes from an external training run whose scripts and split manifest are not stored in this repository).

