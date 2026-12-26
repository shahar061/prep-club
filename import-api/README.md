# Import server

Turns a reel, a TikTok or a video file into a draft recipe. One Vercel function, set up like the video import in the Budapest trip app:

1. The app sends a link with the user's Supabase token. A video from the phone goes into the private `import-videos` bucket first, and the app sends its path.
2. The server adds a row to `recipe_imports` and answers right away. Supabase checks the token and the limit of 30 imports a day there.
3. Instagram videos come through [Apify](https://apify.com/apify/instagram-scraper), TikToks through tikwm.com. Both sites refuse servers that aren't logged in, so there is no direct way. If the video can't be had, the caption alone is used; if that is missing too, the app offers to add the video from the phone.
4. A Gemini Flash-Lite model, called through OpenRouter, watches the video and fills in the recipe.
5. The draft lands in the row, and the app picks it up, even if it was closed meanwhile.

The server has no Supabase key of its own: it acts with the user's token, so it can't touch anyone else's data.

## Setting it up

No credit card is needed, except for buying OpenRouter credit.

1. Apply the database migrations: `supabase db push` (see [docs/supabase-setup.md](../docs/supabase-setup.md)).
2. In Vercel, [import this repository](https://vercel.com/new) as a new project. Set **Root Directory** to `import-api` and add two environment variables:

   | Name | Value |
   |---|---|
   | `OPENROUTER_API_KEY` | A key from [OpenRouter](https://openrouter.ai/settings/keys), with a monthly credit limit |
   | `APIFY_TOKEN` | An API token from [Apify](https://console.apify.com/settings/integrations) |

3. The Android build uses `https://prep-club-six.vercel.app`. For another address, set the Actions variable `IMPORT_API_URL` in this repository (**Settings → Secrets and variables → Actions → Variables**). For local runs, put the address in `env.json`.

Vercel deploys again on every push to `main`. Optional variables: `OPENROUTER_MODEL` (it has to accept video and structured outputs), and `SUPABASE_URL` with `SUPABASE_PUBLISHABLE_KEY` for another Supabase project.

## Costs

- **OpenRouter:** the default model, `google/gemini-3.1-flash-lite`, was $0.25 per million input tokens and $1.50 per million output tokens in December 2026. A one-minute reel should come to about half a US cent (an estimate, not measured).
- **Apify:** about $2.70 per 1,000 reels, according to the Budapest app's notes. The free plan includes $5 a month, and stops rather than charges when that runs out.
- **Vercel:** the free Hobby plan allows functions to run for up to 5 minutes, which is what this one is set to.

## When imports stop working

The function's logs in Vercel say which step failed. If tikwm.com or Apify is down, imports fall back to the caption, or to a video from the phone.

## Working on it

```sh
npm ci
npm run check   # types
npm test
```
