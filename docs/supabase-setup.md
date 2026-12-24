# Supabase setup

Everything here fits Supabase's free plan. Takes about 10 minutes. A build without the Supabase keys runs in demo mode: sign-in, the kitchen and the recipe pool stay on the phone (demo email code: `123456`).

## 1. Create the project

1. Sign in at [supabase.com](https://supabase.com/dashboard) and click **New project**. Pick the free plan and a region near you (Frankfurt is closest to Israel).
2. Run every file in [`supabase/migrations`](../supabase/migrations), oldest first. With the Supabase CLI: `supabase link`, then `supabase db push`, which only runs the ones the project doesn't have yet. Without it: open **SQL Editor**, paste a file and click **Run**, one at a time.

   A later phase can add a file here. Run it before installing that phase's build, or the app can't load what it needs.

## 2. Turn on the email code

Supabase's built-in mailer can't be used here: on the free plan its email templates can't be edited (they contain a link, and the app asks for a code), and it only sends to people on your Supabase team. Connecting your own mailbox fixes both and is free.

1. In a Google account with 2-Step Verification, create an [app password](https://myaccount.google.com/apppasswords) for Prep Club.
2. In Supabase, open **Authentication → Emails → SMTP settings**, turn on custom SMTP and fill in: sender email and username = your Gmail address, sender name `Prep Club`, host `smtp.gmail.com`, port `465`, password = the app password.
3. **Authentication → Emails → Templates**: in both **Magic link** and **Confirm signup**, set the body to:

   ```html
   <h2>Your Prep Club code</h2>
   <p>Type this code in the app: <strong>{{ .Token }}</strong></p>
   ```

## 3. Put the keys in the builds

From **Project Settings → API keys**, copy the **Project URL** and the **publishable key** (`sb_publishable_…`; the older "anon" key also works). Both are meant to be in the app; row-level security protects the data.

- **GitHub builds:** `.github/workflows/android-apk.yml` already has this project's URL and key. To point builds at another project, set the Actions variables `SUPABASE_URL` and `SUPABASE_PUBLISHABLE_KEY` (**Settings → Secrets and variables → Actions → Variables**).
- **Running locally:** copy `env.example.json` to `env.json`, fill it in, and run `flutter run --dart-define-from-file=env.json`.

## 4. Google sign-in

The Google button only shows when `GOOGLE_WEB_CLIENT_ID` is set. It's already set up for this project (Google Cloud project `prep-club-518703`); these are the steps to redo it.

1. In [Google Cloud Console](https://console.cloud.google.com/), create a project and set up the **OAuth consent screen** (External). While it's in testing, only the accounts listed under **Audience → Test users** can sign in; publishing it needs a home page and a privacy policy.
2. **Credentials → Create credentials → OAuth client ID**:
   - Type **Android**, package `com.shahar061.prepclub`, SHA-1 `F8:74:CC:91:64:A6:F3:23:9F:A1:70:22:4A:E2:30:3C:E5:7A:5D:0E` (the test-build signing key that GitHub Actions uses; an app built with another key needs its own SHA-1 here).
   - Type **Web application** (no redirect needed). Copy its client ID.
3. In Supabase, **Authentication → Sign In / Providers → Google**: turn it on, paste the **web** client ID into *Client IDs*, and save.
4. GitHub builds have the web client ID in `.github/workflows/android-apk.yml` (the `GOOGLE_WEB_CLIENT_ID` Actions variable overrides it). For local runs, put it in `env.json`.

Sign in with Apple comes with the iOS release.

## Testing the database locally

`scripts/test_db.sh` applies the migrations to a throwaway Postgres database (with a stub of Supabase's `auth` schema) and checks the row-level security, kitchen functions, recipe pool and imports. CI runs it on every pull request.
