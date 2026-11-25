# Porchtill

The garage sale without the chaos. Everyone in the family sells from their own phone: every item has a number and an
owner, **Sold** counts only once, the total is live on every phone, and at the end of the day you see how much each
owner gets.

Flutter (iOS + Android) on **AppAmbit** — Database, Cloud Code, Analytics and crash reports. App 05 of the
"7 apps in 7 days" series.

| File | What |
|---|---|
| `AGENTS.md` | Rules for coding agents |
| `DESIGN.md` · `design/screens/` | The look and the 14 approved screens |
| `prompts.md` | The one prompt the app is built with |
| `assets/` | Rubik (OFL) and the app icon |
| `docs/tech/porchtill/` | Tech spec and user stories (local, not versioned) |

## Setup

1. `.env` holds both AppAmbit App Keys (git-ignored; template `.env.example`).
2. `flutter pub get` · `flutter run`

Branches: `main` = the Flutter scaffold, untouched · `dev` = all the work.
