# Import worker (not used)

> Replaced by [`import-api/`](../import-api), which needs no Google Cloud billing. This was never deployed, and the app no longer talks to it.

Turns a reel, a TikTok or a video file into a draft recipe. A small Python service on Google Cloud Run:

1. The app sends a link (or the video) with the user's Supabase token.
2. The worker adds a row to `recipe_imports` and answers right away. Supabase checks the token and the limit of 30 imports a day there.
3. `yt-dlp` downloads the video and caption. If the video is refused, the caption alone is used; if that is missing too, the app offers to add the video from the phone.
4. A Gemini Flash-Lite model, called through OpenRouter, watches the video and fills in the recipe.
5. The draft lands in the row, and the app picks it up, even if it was closed meanwhile.

The worker holds one secret, the OpenRouter key. It has no Supabase key of its own: it acts with the user's token, so it can't touch anyone else's data.

## Setting it up

You need a [Google Cloud](https://console.cloud.google.com/billing) billing account linked to the project `prep-club-518703` (Cloud Run asks for a card, even for free use) and an [OpenRouter](https://openrouter.ai/settings/credits) account with a few dollars of credit.

1. Apply the database migration: `supabase db push` (see [docs/supabase-setup.md](../docs/supabase-setup.md)).
2. Create an [OpenRouter API key](https://openrouter.ai/settings/keys) and give it a monthly credit limit, such as $5.
3. Run `worker/deploy.sh` with a signed-in [gcloud](https://cloud.google.com/sdk/docs/install). It asks for the key once and stores it in Secret Manager.
4. It prints the worker's address. Save it as the Actions variable `IMPORT_WORKER_URL` in this repository (**Settings → Secrets and variables → Actions → Variables**), and in `env.json` for local runs. Builds made after that can import.

## Costs

- **OpenRouter:** the default model, `google/gemini-3.1-flash-lite`, was $0.25 per million input tokens and $1.50 per million output tokens in December 2026. A one-minute reel should come to about half a US cent (an estimate, not measured). Set `OPENROUTER_MODEL` when deploying to try another; it has to accept video and structured outputs.
- **Cloud Run:** the free tier covers 240,000 vCPU-seconds a month. An instance can stay up to 15 minutes after an import, so that is at least 260 separate imports a month.

## When imports stop working

Instagram and TikTok change often and refuse some downloads, more so from cloud servers. Run `worker/deploy.sh` again first: it picks up the latest `yt-dlp`. The logs say what went wrong: `gcloud run services logs read import-worker --region europe-west1`.

## Working on it

```sh
cd worker
python3 -m venv .venv && .venv/bin/pip install -r requirements.txt pytest   # also needs ffmpeg
.venv/bin/python -m pytest
```
