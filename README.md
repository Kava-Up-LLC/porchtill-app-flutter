<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="https://assets.appambit.com/logo-dark.svg">
  <source media="(prefers-color-scheme: light)" srcset="https://assets.appambit.com/logo-light.svg">
  <img src="https://assets.appambit.com/logo-light.svg" alt="AppAmbit" width="280">
</picture>

<br><br>

<img src="assets/branding/icon.png" alt="Porchtill icon" width="96">

# Porchtill — the garage sale without the chaos (Flutter)

**The whole family sells from their own phones: every item has a number and an owner, Sold counts only once, the
total is live on every phone, and at the end of the day you see how much each owner gets. Database, Cloud Code,
Analytics and crash reports on [AppAmbit](https://appambit.com) — no server of your own, no login.**

App **05 / 07** of the *7 apps in 7 days* series — built with **one prompt**.

![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.11-0175C2?logo=dart&logoColor=white)
![Backend](https://img.shields.io/badge/backend-AppAmbit%20Cloud%20Code-16A085)
![Tests](https://img.shields.io/badge/tests-24%20app%20%2B%2012%20cloud-27AE60)

[![Facebook](https://img.shields.io/badge/Facebook-AppAmbit-1877F2?logo=facebook&logoColor=white)](https://www.facebook.com/profile.php?id=61583377906035)
[![Instagram](https://img.shields.io/badge/Instagram-@appambit-E4405F?logo=instagram&logoColor=white)](https://www.instagram.com/appambit/)
[![YouTube](https://img.shields.io/badge/YouTube-@AppAmbit-FF0000?logo=youtube&logoColor=white)](https://www.youtube.com/@AppAmbit)

</div>

---

## Contents

- [What this is](#what-this-is)
- [Built with one prompt](#built-with-one-prompt)
- [Quick start](#quick-start)
- [Backend setup (AppAmbit)](#backend-setup-appambit)
- [How it is put together](#how-it-is-put-together)
- [What's included](#whats-included)
- [Make it yours](#make-it-yours)
- [Checks](#checks)
- [Learn more](#learn-more)
- [Follow AppAmbit](#follow-appambit)

## What this is

At a family garage sale, everyone is selling at once: Mom takes cash for the lamp, Leo sells the skateboard, Dad
can't remember if the chair already went. At the end of the day nobody knows whose money is whose. **Porchtill** puts
the whole sale on everyone's phone:

- **Start a sale, share a code.** The others join with the 6-character code and their name.
- **Every item has a number and an owner** — a colored sticker per owner, like the dots on a real price tag.
- **Sold counts only once.** If two phones tap Sold on the same item, the second one hears who sold it first.
- **The total is live on every phone,** refreshed every 5 seconds while the screen is open.
- **End of day:** how much each owner gets, adding up to the total.
- **No login, no notifications:** the phone remembers its sale. **Online only:** a failure shows "No connection"
  with Retry.

<div align="center">

| Items | Already sold | End of day |
|:---:|:---:|:---:|
| <img src="design/screens/07_items.png" alt="Items" width="230" /> | <img src="design/screens/10_already_sold.png" alt="Already sold" width="230" /> | <img src="design/screens/13_end_of_day.png" alt="End of day" width="230" /> |
| *Every item, every owner.* | *Nothing is sold twice.* | *Whose money is whose.* |

</div>

> Approved design screens. Design: **"Dot Stickers"** — every owner is a sticker color. All 14 screens in
> [`design/screens/`](design/screens/), the rules in [DESIGN.md](DESIGN.md).

## Built with one prompt

The whole app — backend, app, tests and a real run on two phones — was built with **one prompt** sent to a coding
agent (Claude Code) with the **AppAmbit MCP** connected. It's in **[`prompts.md`](prompts.md)**, ready to paste:

| Step | Where | What it builds |
|---|---|---|
| 0 | By hand | The two AppAmbit apps and their keys in `.env` |
| 1 | Agent + AppAmbit MCP + Flutter | Everything: backend, the app, tests, the real test on two phones |

No Firebase and no push credentials: Porchtill has no notifications.

## Quick start

**Prerequisites:** Flutter with Dart `^3.11`, Xcode and/or Android Studio, and an
[AppAmbit account](https://appambit.com) with **Database** and **Cloud Code** enabled.

```bash
git clone <your fork> porchtill && cd porchtill
cp .env.example .env     # fill in both App Keys
flutter pub get
flutter run
```

`.env` (git-ignored, never commit it):

```
APPAMBIT_IOS_APP_KEY=<your iOS app key>
APPAMBIT_ANDROID_APP_KEY=<your Android app key>
```

Branches: `main` = the Flutter scaffold, untouched · `develop` = all the work.

## Backend setup (AppAmbit)

Paste the prompt in [`prompts.md`](prompts.md) with the AppAmbit MCP connected and the agent creates all of this.

### Database — `PorchtillDb`

Linked to **both** apps, so an iPhone and an Android phone see the same sale. Run
[`cloud_functions/schema.sql`](cloud_functions/schema.sql) once: 4 tables (`sales`, `members`, `owners`, `items`)
and the index that lists a sale's items by status.

> When running the DDL through the AppAmbit MCP, strip the `--` comments first: the tool's SQL guard rejects
> statements that carry them.

### Cloud Code

Six functions, HTTP trigger on both apps. Full contract and rules in
**[cloud_functions/README.md](cloud_functions/README.md)**.

| Function | Does |
|---|---|
| `sale` | Start a sale, peek at one by code, join it, read it |
| `owners` | Add an owner with a sticker color (at most 7, each color once) |
| `items` | List with search and filters, add, next number |
| `sell` | Mark an item sold — only if nobody sold it first |
| `undo` | Put a sold item back on the table |
| `summary` | End of day: how much each owner gets, adding up to the total |

- **The phone never writes to the database.** Every function takes the phone's `device_id` and refuses
  (`NOT_MEMBER`) a phone that is not in the sale.
- **Sold only once:** `sell` is one conditional `UPDATE … WHERE status = 'available'`. If no row changes, someone
  else was first: the answer is `ALREADY_SOLD`, with who sold it and how many seconds ago.
- **Item numbers come from the cloud,** picked inside the `INSERT`; a unique index catches a tie between two phones.
- All times come from the database clock.
- `_shared.mjs` + `parts/<name>.mjs` are the source; run `node cloud_functions/make.mjs` to build the deployable
  files. Never edit `sale.mjs`, `owners.mjs`, `items.mjs`, `sell.mjs`, `undo.mjs` or `summary.mjs` by hand.

## How it is put together

```
lib/
├── main.dart            dotenv → AppAmbitSdk.start → runApp
├── app.dart             Start, or straight into the sale; Items and Summary under the floating tab bar
├── core/                theme tokens, money, sale codes, the poller, shared widgets,
│   └── appambit/        …and the only place that touches the AppAmbit SDK
└── features/            start · owners · items · summary
                         views → controllers (ChangeNotifier) → repositories → core/appambit
```

No state-management package: controllers extend `ChangeNotifier` and views rebuild with `ListenableBuilder`. The
item rules live in `lib/features/items/item_draft.dart` as plain Dart, so they are tested without widgets.

Things that came out of running it for real:

- Cloud Code calls go out **one at a time** (`AppAmbitCloudService`). Several at once never come back.
- **Live without sockets:** only the tab on screen is built, and only it refreshes every 5 seconds — and once more
  when the app comes back to the foreground.
- **Cold-start retry:** on a fresh install the SDK may not have its token yet, and the first call fails before
  anything is sent. The call is retried a few times, which is safe even for Sold.

## What's included

| Area | Where |
|---|---|
| Start a sale, join with a code, the sale code screen | `lib/features/start/` |
| Owners with sticker colors | `lib/features/owners/` |
| Items: list, search, filters, new item, Sold / Undo, already sold | `lib/features/items/` |
| End-of-day summary per owner, share | `lib/features/summary/` |
| AppAmbit Cloud Code, Analytics and diagnostics | `lib/core/appambit/` |
| Rubik (OFL) and the app icon | `assets/` |
| Cloud Code sources, schema and tests | `cloud_functions/` |

## Make it yours

- **App keys** — your own, in `.env`.
- **App name** — `ios/Runner/Info.plist` (`CFBundleDisplayName`) and `android/app/src/main/AndroidManifest.xml`
  (`android:label`).
- **Bundle id / applicationId** — `com.kavaup.porchtill` (change it with `dart run change_app_package_name:main
  <new.id>`).
- **App icon** — replace `assets/branding/icon.png` and `icon_foreground.png`, then
  `dart run flutter_launcher_icons`.

## Checks

```bash
flutter analyze                          # no issues
flutter test                             # 24 unit and widget tests
node --test cloud_functions/*.test.mjs   # 12 cloud tests against in-memory SQLite
```

The cloud tests include **two `sell` calls on the same item at once → exactly one ok and one `ALREADY_SOLD`**.

Against the real backend, on real devices or simulators — two runs, one per phone, so they share one sale:

```bash
# Phone 1: starts a sale as "Mom", adds owners and items, sells one. Prints CODE=…, SALE_ID=…, MOM_DEVICE=…, BOARD_ID=…
flutter test integration_test/real_run_test.dart -d <iphone>

# Phone 2: joins as "Leo", sees the same total, and taps Sold on an item Mom already sold → "Already sold by Mom"
flutter test integration_test/real_run_test.dart -d <android> \
  --dart-define=CODE=… --dart-define=MOM_DEVICE=… --dart-define=BOARD_ID=…

# A test crash (the app goes down; it shows up in AppAmbit Diagnostics the next time the app opens)
flutter test integration_test/test_crash_test.dart -d <device> --dart-define=SALE_ID=… --dart-define=DEVICE_ID=…
```

`real_run_test.dart` writes real rows for a throwaway sale; delete them afterwards by `SALE_ID`.

## Learn more

- [prompts.md](prompts.md) — the one prompt the app was built with
- [cloud_functions/README.md](cloud_functions/README.md) — every function's contract and the rules they keep
- [DESIGN.md](DESIGN.md) · [design/screens/](design/screens/) — the look
- [AGENTS.md](AGENTS.md) — rules for coding agents
- [AppAmbit](https://appambit.com) · [AppAmbit docs](https://docs.appambit.com) · [Flutter docs](https://docs.flutter.dev)

## Follow AppAmbit

New apps every week, built on AppAmbit with an AI agent:

- **Facebook** — [facebook.com/AppAmbit](https://www.facebook.com/profile.php?id=61583377906035)
- **Instagram** — [@appambit](https://www.instagram.com/appambit/)
- **YouTube** — [@AppAmbit](https://www.youtube.com/@AppAmbit)

---

<div align="center"><sub>Built with Flutter + AppAmbit. One prompt, a real app with a backend.</sub></div>
