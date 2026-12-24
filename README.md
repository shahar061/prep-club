# Prep Club

A shared recipe pool for two people who meal-prep once a week. Save recipes from Instagram reels and TikToks, swipe together to pick next week's dishes, and walk into the supermarket with one merged shopping list. Built with Flutter for iOS and Android, in English and Hebrew (right-to-left).

Design canvas: https://claude.ai/artifact/P8cL4sHJyktrzmdeXdfuSX

| Pool | Plan together | Recipe | Kitchen | Hebrew |
|---|---|---|---|---|
| ![](docs/screenshots/en_pool.png) | ![](docs/screenshots/en_plan.png) | ![](docs/screenshots/en_recipe.png) | ![](docs/screenshots/en_kitchen.png) | ![](docs/screenshots/he_pool.png) |

## Roadmap

| Phase | What lands | Status |
|---|---|---|
| 1 | App shell: theme, English/Hebrew + RTL, navigation, every screen on sample data | Done |
| 2 | Supabase: sign-in (email code, Google; Apple with iOS), shared kitchen, invite codes | Done |
| 3 | Recipe pool stored in Supabase, live sync between both phones | Done |
| 4 | Import: share sheet → import server on Vercel (Apify, tikwm) → LLM via OpenRouter → recipe | In review |
| 5 | Real swipe matching, weekly menu, shopping list synced while shopping | |
| 6 | XP, Saturday streak with free skips, badges, push (max 3 a week) | |
| 7 | TestFlight and Google Play internal testing | |

## Running it

```sh
flutter pub get
flutter run
```

Sign-in, the shared kitchen and the recipe pool use Supabase: follow [docs/supabase-setup.md](docs/supabase-setup.md), then run with `flutter run --dart-define-from-file=env.json`. Without those keys the app runs in demo mode, with sign-in and the kitchen kept on the phone and a sample pool that resets on restart (the demo email code is `123456`). The menu, partner swipes and XP are still sample data (`lib/data/sample_data.dart`) until later phases. In demo mode, importing a link always gives the same sample recipe; for real imports, deploy the [import server](import-api/README.md).

```sh
flutter analyze
flutter test test/unit test/widget
scripts/test_db.sh   # database rules, needs a local Postgres
(cd import-api && npm ci && npm test)   # import server
```

## Test builds on your phone

Same setup as the Budapest trip app: no Mac needed.

- **Android**: every push to `main` and every PR builds an APK and attaches it to a GitHub pre-release (`android-latest`, or `android-pr-<number>`). Open the release on your phone, tap the `.apk`, install. Builds are signed with a private key from the repository secrets `ANDROID_KEYSTORE_BASE64` and `ANDROID_KEYSTORE_PASSWORD` (key alias `testbuilds`), so new versions install over old ones. To sign the same way on a Mac, put the keystore and a `key.properties` (`storeFile`, `storePassword`, `keyAlias`, `keyPassword`) in `android/`; both are ignored by Git.
- **iOS** (on hold): the "iOS TestFlight" workflow archives the app on a macOS runner and uploads it to TestFlight. For now it only runs when started by hand from the Actions tab; after the setup below, add the `push` trigger back to run it on every push to `main`.

One-time iOS setup (Apple Developer team `25SDULH784`, same as budapest-trip):
1. Register the bundle ID `com.shahar061.prepclub` (Certificates, IDs & Profiles > Identifiers).
2. Create the app in App Store Connect with that bundle ID, and add yourselves as internal testers.
3. Create an **App Store** provisioning profile for `com.shahar061.prepclub` with your existing Apple Distribution certificate, download it, and `base64 -i profile.mobileprovision | pbcopy`.
4. In this repo's Settings > Secrets and variables > Actions, add `IOS_PROFILE_BASE64` (from step 3) and copy over the same values budapest-trip uses for `ASC_KEY_ID`, `ASC_ISSUER_ID`, `ASC_KEY_P8`, `IOS_DIST_P12_BASE64` and `IOS_DIST_P12_PASSWORD`.
5. Run the "iOS TestFlight" workflow from the Actions tab.

Play Store and App Store release builds (a real Android upload key, store listings) come in Phase 7.

## Layout

```
lib/
  app.dart, main.dart        App setup, locale, theme
  core/                      Router, theme (colors, fonts), shared "chunky" widgets, l10n helpers
  data/                      Models and Riverpod notifiers (pool, menu, swipes, shopping list)
  features/<screen>/         One folder per screen, plus its controller where it has one
  l10n/app_en.arb, app_he.arb  Strings (generated code in l10n/gen)
import-api/                  Import server: reel, TikTok or video in, draft recipe out
assets/google_fonts/         Bundled fonts (Bricolage Grotesque, DM Sans, Rubik), SIL OFL 1.1
```

State lives in Riverpod notifiers. The pool, kitchen and sign-in talk to Supabase through the repositories in `lib/data`; later phases swap the remaining in-memory bodies for Supabase calls without changing the screens.
