#!/usr/bin/env bash
# Deploys the import worker to Cloud Run. Run it again to update: every run
# rebuilds the image with the latest yt-dlp, which is the first thing to try
# when reels or TikToks stop downloading. See README.md for the setup.
set -euo pipefail
cd "$(dirname "$0")"

project="${GCP_PROJECT:-prep-club-518703}"
region="${GCP_REGION:-europe-west1}"
supabase_url="${SUPABASE_URL:-https://xvldxzbefmssctdxzioy.supabase.co}"
# Public by design: it ships in the app.
supabase_key="${SUPABASE_PUBLISHABLE_KEY:-sb_publishable_O1TRwX7X1bscIV-AwZdjbQ_ypeCABst}"
secret=openrouter-api-key
account="import-worker@$project.iam.gserviceaccount.com"

gcloud services enable run.googleapis.com cloudbuild.googleapis.com artifactregistry.googleapis.com \
  secretmanager.googleapis.com --project "$project"

# The worker runs as an account that can read its one secret and nothing else.
gcloud iam service-accounts describe "$account" --project "$project" >/dev/null 2>&1 ||
  gcloud iam service-accounts create import-worker --display-name "Import worker" --project "$project"

if ! gcloud secrets describe "$secret" --project "$project" >/dev/null 2>&1; then
  read -rsp "Paste the OpenRouter API key (it stays hidden): " key && echo
  printf %s "$key" | gcloud secrets create "$secret" --data-file=- --project "$project"
fi
gcloud secrets add-iam-policy-binding "$secret" --member "serviceAccount:$account" \
  --role roles/secretmanager.secretAccessor --project "$project" >/dev/null

# --no-cpu-throttling keeps the CPU on after the reply, while a job runs.
# One instance at most caps the bill. Anyone can reach the address, but the
# worker only acts for people signed in to the app.
gcloud run deploy import-worker --source . --project "$project" --region "$region" \
  --service-account "$account" --allow-unauthenticated \
  --cpu 1 --memory 1Gi --min-instances 0 --max-instances 1 --no-cpu-throttling --timeout 300 \
  --set-env-vars "SUPABASE_URL=$supabase_url,SUPABASE_PUBLISHABLE_KEY=$supabase_key${OPENROUTER_MODEL:+,OPENROUTER_MODEL=$OPENROUTER_MODEL}" \
  --set-secrets "OPENROUTER_API_KEY=$secret:latest"

echo "IMPORT_WORKER_URL:"
gcloud run services describe import-worker --project "$project" --region "$region" --format 'value(status.url)'
