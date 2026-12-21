# Prep Club

A shared recipe pool for two people who meal-prep once a week. Save recipes from Instagram reels and TikToks, swipe together to pick next week's dishes, and walk into the supermarket with one merged shopping list. Built with Flutter for iOS and Android, in English and Hebrew (right-to-left).

Design canvas: https://claude.ai/artifact/P8cL4sHJyktrzmdeXdfuSX

| Pool | Plan together | Recipe | Kitchen | Hebrew |
|---|---|---|---|---|
| ![](docs/screenshots/en_pool.png) | ![](docs/screenshots/en_plan.png) | ![](docs/screenshots/en_recipe.png) | ![](docs/screenshots/en_kitchen.png) | ![](docs/screenshots/he_pool.png) |

## Roadmap

| Phase | What lands | Status |
|---|---|---|
| 1 | App shell: theme, English/Hebrew + RTL, navigation, every screen on sample data | In review |
| 2 | Supabase: sign-in (Apple, Google, email link), shared kitchen, invite codes | Next |
| 3 | Recipe pool stored in Supabase, live sync between both phones | |
| 4 | Import: share sheet → Cloud Run worker (yt-dlp) → LLM via OpenRouter → recipe | |
| 5 | Real swipe matching, weekly menu, shopping list synced while shopping | |
| 6 | XP, Saturday streak with free skips, badges, push (max 3 a week) | |
| 7 | TestFlight and Google Play internal testing | |

## Running it

```sh
flutter pub get
flutter run
```

Phase 1 has no backend: sign-in buttons just remember you locally, and the pool, menu, partner swipes and XP are sample data (`lib/data/sample_data.dart`). Importing a link simulates the pipeline and adds a sample recipe.

```sh
flutter analyze
flutter test test/unit test/widget
```

## Layout

```
lib/
  app.dart, main.dart        App setup, locale, theme
  core/                      Router, theme (colors, fonts), shared "chunky" widgets, l10n helpers
  data/                      Models and Riverpod notifiers (pool, menu, swipes, shopping list)
  features/<screen>/         One folder per screen, plus its controller where it has one
  l10n/app_en.arb, app_he.arb  Strings (generated code in l10n/gen)
assets/google_fonts/         Bundled fonts (Bricolage Grotesque, DM Sans, Rubik), SIL OFL 1.1
```

State lives in Riverpod notifiers. Later phases swap the in-memory bodies for Supabase calls without changing the screens.
