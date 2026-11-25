# AGENTS.md — porchtill_app (Porchtill)

Guide for any coding agent (Claude Code, Codex, Cursor…) working in this repo. Read it first.
Behavioral guidelines in the parent `../CLAUDE.md` (apps_cms) apply here too: think first, keep it simple,
touch only what you must, verify.

## What this is

Porchtill — the garage sale without the chaos. A family runs one sale from several phones: items with a number and an
owner, **Sold** recorded only once, a live total, and how much each owner gets at the end of the day.
A Flutter app (iOS + Android) on AppAmbit: Database, Cloud Code, Analytics and crash reports.
App 05 of the "7 apps in 7 days" series.

## Source of truth

| File | Defines |
|---|---|
| **`docs/tech/porchtill/tech_porchtill.md`** | Everything: scope (6 features, nothing more), rules, data model, the cloud functions, folder structure, how state works, screens, acceptance criteria, risks. |
| `docs/tech/porchtill/hus_porchtill.md` | The user stories with Given/When/Then acceptance criteria. |
| `DESIGN.md` + `design/screens/*.png` | The look: tokens, components and the 14 approved screens. Open the PNGs before building a screen. |
| `prompts.md` | The one prompt the app is built with. |

Build only what the spec describes. If something is missing or unclear, ask — don't invent features.

## Hard rules

1. **No state-management packages** (`provider`, `riverpod`, `bloc`, `get_it`, `mobx`…). Controllers extend
   `ChangeNotifier`; views use `ListenableBuilder`. **No `setState` for app data** (spec §7.2).
2. **No other packages** than the ones in spec §3 without asking.
3. All AppAmbit SDK calls live in `lib/core/appambit/`. Views never touch the SDK.
4. **The phone never writes to the database.** Everything goes through Cloud Code with the `device_id`; a function
   only touches a sale the device is a member of.
5. **Sold only once** is decided in the cloud by one conditional `UPDATE` (spec §6). Never check-then-write from the phone.
6. Money is integer cents everywhere; format only in the UI.
7. Online only: no cache, no queue, no sync-later. Network failure → "No connection" banner + Retry.
8. Screens in English. No login, no accounts. No photos (out of scope).
9. Never print, paste or commit App Keys or `.env` (it is already filled; read it only through `flutter_dotenv`).
10. Work on branch **`dev`**. Never commit to `main`. Commit at the end, clear messages.
    `docs/` is local only (git-ignored) — never force-add it.
11. In UI copy, comments for the video and summaries, don't say "server" — say "AppAmbit" or "the cloud".
12. Design: match `DESIGN.md` and `design/screens/`. Tokens live in `lib/core/theme/`, never hard-coded in views.
    Rubik and the app icon are already in `assets/`; don't download others.
13. App id: change it with `change_app_package_name`; icons with `flutter_launcher_icons` — not by hand.
14. Test crash: long-press the sale name on the Items tab → `AppAmbitSdk.generateTestCrash()` (spec §10).

## Commands

```bash
flutter pub get
flutter analyze
flutter test
node --test cloud_functions/*.test.mjs
flutter run -d <device>          # flutter devices
flutter build apk --debug
flutter build ios --debug --no-codesign
```

## Reference code (read, don't copy blindly)

- `../rushagram_app/cloud_functions/` and `../foodmorrow_app/cloud_functions/` — Cloud Code contract, `fake_ctx.mjs`,
  tests against in-memory SQLite, one file per function (Foodmorrow's `make.mjs` stitches shared helpers).
- `../foodmorrow_app/lib/core/appambit/` and `lib/main.dart` — SDK start with per-platform keys, error mapping, test
  crash, the "first cold call on Android" fix.

Take the SDK knowledge and the patterns, not their features.

## At the end

End with a short table: **What the agent did** — one column for **AppAmbit**, one for **the Porchtill app** — in plain
words, with counts (tables, functions, screens, tests). It goes on screen in the video.
