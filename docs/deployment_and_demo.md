# SkinAugment AI Pro — Local Run, Deployment & Demo Guide

> **Disclaimer:** SkinAugment AI is an image classification and research tool. It does not provide medical diagnosis or treatment recommendations.

## Architecture

```text
Flutter Web (skinaugmentpro_flutter)
        │  HTTPS / Serverpod RPC (served via FlutterRoute)
        ▼
Serverpod 4.2.0 Backend (skinaugmentpro_server)
  • Official Email OTP Auth (serverpod_auth_idp)
  • PostgreSQL (PredictionRecord history)
  • Private storage bucket (consented photos + Grad-CAM only)
  • Shared secret stored via config/passwords.yaml (local) / scloud password (cloud)
        │  HTTPS + X-API-Key (server-to-server only; no CORS)
        ▼
FastAPI Inference Service (inference_service/)
  • Reuses existing model.py & models/efficientnet_b0_phase4_best.pth
  • Exact classes: ['acne', 'blackheads', 'dark spots', 'pores', 'wrinkles']
  • Endpoints: GET /health, POST /predict, POST /gradcam
```

The browser never calls FastAPI directly and never sees `INFERENCE_SERVICE_URL` or `INFERENCE_API_KEY`.

---

## 1. Local Development (macOS)

Open **two terminals** in `/Users/shannu/Downloads/SkinAugment_AI_App`:

### Terminal 1 — FastAPI Inference Service

Read `inferenceApiKey` from `skinaugmentpro/skinaugmentpro_server/config/passwords.yaml` (gitignored, never printed or committed) and start uvicorn:

```bash
export INFERENCE_API_KEY="$(python3 -c "import re, pathlib; t=pathlib.Path('skinaugmentpro/skinaugmentpro_server/config/passwords.yaml').read_text(); m=re.search(r'inferenceApiKey:\s*\"([^\"]+)\"', t); print(m.group(1))")"
export MODEL_PATH="$(pwd)/models/efficientnet_b0_phase4_best.pth"
.venv/bin/uvicorn inference_service.main:app --host 127.0.0.1 --port 8000 --workers 1
```

Health check:
```bash
curl -s http://127.0.0.1:8000/health
```

### Terminal 2 — Serverpod 4.2.0 + Embedded Postgres + Flutter Web

```bash
source ~/.serverpod/env.sh
cd skinaugmentpro/skinaugmentpro_server
serverpod run flutter_build
dart bin/main.dart --mode development --apply-migrations
```

Open `http://localhost:8082` in Chrome.
- During development, email sign-up / sign-in verification codes are printed in **Terminal 2** (no SMTP server needed).
- Or use `serverpod start` inside `skinaugmentpro/` for full-stack hot reload.

---

## 2. Cloud Deployment (Requires Your Interactive Login & Hosting Choice)

No paid service or cloud login has been created automatically.

### A. Serverpod Cloud (Starter Plan)
- **Cost & trial:** 1-month free trial on your first Starter project (**no credit card required**; covers the Jan 20, 2027 hackathon deadline). After 1 month: **\$5/month + usage**, or suspended if no billing method is added.
- **Steps (in your terminal):**
  ```bash
  source ~/.serverpod/env.sh
  cd skinaugmentpro/skinaugmentpro_server
  scloud auth login
  serverpod run flutter_build
  scloud launch
  ```
- **Set secrets in Serverpod Cloud** (after deploying FastAPI in step B):
  ```bash
  scloud password set inferenceApiKey --value "<SAME_RANDOM_SECRET_AS_FASTAPI>"
  scloud password set inferenceServiceUrl --value "https://<YOUR_FASTAPI_HOST>"
  ```
- **Note on email verification:** `ServerpodCloudEmailIdpConfig` automatically uses Serverpod Cloud's managed email service (`scloudAuthEmailKey`) in staging and production — no SMTP setup needed.

### B. FastAPI Inference Service (`inference_service/Dockerfile`)

**Measured memory (macOS `arm64`, single request):**
- `/predict` peak RSS: **`490.7 MiB`**
- `/gradcam` peak RSS: **`671.2 MiB`**

> **Important host warning:** Do **not** deploy PyTorch + Grad-CAM on a **512 MB RAM** host (such as Render Free or Render Starter \$7/mo) — it is very likely to crash with Out-Of-Memory (OOM). Use **≥ 1 GiB RAM (2 GiB recommended)**.

Options to compare before deploying:
1. **Google Cloud Run (recommended if you have/add a billing account):**
   - **Always Free monthly allowances:** Cloud Run (`180,000` vCPU-s, `360,000` GiB-s, `2M` requests in Tier 1 regions like `us-central1`), Cloud Build (`2,500` build-minutes on default machine), Secret Manager (`6` active secret versions, `10,000` accesses).
   - **Small potential cost to watch:** Artifact Registry free storage is **`0.5 GiB/month`**. A CPU-only PyTorch Docker image is typically larger than `0.5 GiB` (roughly **~0.9–1.5 GiB**), so keeping 1 image tag stored may cost a small amount (pennies/month) beyond the free 0.5 GiB. Always delete old tags after redeploying.
   - **Build using `inference_service/cloudbuild.yaml`** (so Cloud Build uses `inference_service/Dockerfile` from repo root without duplicating a root Dockerfile):
   ```bash
   export PROJECT_ID="your-gcp-project-id"
   export REGION="us-central1"
   export IMAGE="$REGION-docker.pkg.dev/$PROJECT_ID/skinaugment/inference:latest"

   # 1. Build container via Cloud Build (uses default free-tier machine)
   gcloud builds submit --config inference_service/cloudbuild.yaml \
     --substitutions _IMAGE="$IMAGE" .

   # 2. Deploy to Cloud Run (2 GiB RAM + concurrency 1 prevents Grad-CAM RAM stacking)
   gcloud run deploy skinaugment-inference \
     --image "$IMAGE" \
     --region "$REGION" \
     --memory 2Gi \
     --cpu 1 \
     --concurrency 1 \
     --max-instances 2 \
     --set-secrets="INFERENCE_API_KEY=skinaugment-inference-api-key:latest" \
     --allow-unauthenticated
   ```
   *(Application auth is enforced by `X-API-Key` + `INFERENCE_API_KEY` from Secret Manager; the service fails closed with HTTP 503 if unset.)*
2. **Hugging Face Spaces (Docker SDK):** 16 GB RAM CPU Basic is \$0/hr, **but requires a paid PRO plan (\$9/mo)**.
3. **Self-hosted VM / college server with Docker & HTTPS:** Free if your team already has one with ≥ 2 GiB RAM.

---

## 3. Verification Commands

```bash
# 1. Checkpoint unchanged
shasum -a 256 models/efficientnet_b0_phase4_best.pth
# Expected: 0c25ec953ecc8a259a6c12816eed73538956b2823f0c0f27599fc513c0234032

# 2. FastAPI security & validation tests (11 tests)
.venv/bin/python -m unittest inference_service/tests/test_inference.py -v

# 3. Prediction parity tests against external Phase 1 baseline
.venv/bin/python scripts/check_parity.py \
  --images-dir ~/Downloads/skinaugment_private_tests/images \
  --baseline ~/Downloads/skinaugment_private_tests/baseline_predictions.json \
  --endpoint /predict

.venv/bin/python scripts/check_parity.py \
  --images-dir ~/Downloads/skinaugment_private_tests/images \
  --baseline ~/Downloads/skinaugment_private_tests/baseline_predictions.json \
  --endpoint /gradcam

# 4. Serverpod & Flutter analyzers + tests
source ~/.serverpod/env.sh
cd skinaugmentpro
dart analyze skinaugmentpro_client skinaugmentpro_server
(cd skinaugmentpro_flutter && flutter analyze && flutter test)
(cd skinaugmentpro_server && dart test)
```

---

## 4. Hackathon Demo Flow (3–4 Minutes)

1. Open the landing page — highlight the **non-medical-diagnosis disclaimer**, EfficientNet-B0 (91.95% reported test accuracy), and exact 5 classes.
2. Sign in / register via Serverpod official email OTP auth.
3. Upload a JPG/PNG image (show validation rejecting a wrong file type), leave **consent unchecked**, toggle **Grad-CAM on**, and click **Predict** — show predicted class, confidence, all 5 class probabilities, and side-by-side Grad-CAM heatmap with the model-focus explanation.
4. Open **History** — show the record saved as **Metadata only** (no photo retained).
5. Run another prediction **with consent checked** → open **History** → click **View Photo & Grad-CAM** (fetched securely from private storage, no public URL).
6. Delete the record (and optionally show **Delete All History**) to prove user control over personal data.
