# The prompt behind Porchtill

Porchtill is the garage sale without the chaos. The whole family sells from their own phones: every item has a number
and an owner, nothing is sold twice, the total is live, and at the end of the day you know whose money is whose.

> *As a family running a garage sale together, I want anyone helping to mark items as sold from their own phone, so
> the total is right, nothing is sold twice and we know how much each person made.*

The app is built with **one prompt** sent to a coding agent (Claude Code) with the **AppAmbit MCP** connected.

| Step | Where | What it builds |
|---|---|---|
| 0 | By hand (done) | The two AppAmbit apps and their keys in `.env` |
| 1 | Agent + AppAmbit MCP + Flutter | Everything: backend, the app, tests, the real test on two phones |

---

## 0. By hand (done 2026-11-25)

1. AppAmbit: **Porchtill - App - iOS** and **Porchtill - App - Android**. Both App Keys are in `.env` (git-ignored).

No Firebase and no push credentials: Porchtill has no notifications.

Record the terminal while the prompt is pasted (1 s still before, paste, Enter, 5 s after). It goes in the video.

---

## 1. The prompt

```text
Build Porchtill, a garage sale app for iPhone and Android, on AppAmbit, from start to finish.
Use the AppAmbit MCP (call get-started-tool first) with the apps "Porchtill - App - iOS" and
"Porchtill - App - Android". Follow AGENTS.md, docs/tech/porchtill/tech_porchtill.md,
docs/tech/porchtill/hus_porchtill.md, DESIGN.md and the screens in design/screens/ (open them).

The idea: a family runs one garage sale from several phones. Someone starts a sale and gets a
code; the others join with the code and their name. Every item has a number and an owner (Mom,
Dad, Leo, Grandma). Anyone taps Sold; the cloud records it only if nobody sold it first, so
nothing is sold twice. The total is live on every phone, and the end-of-day summary says how much
each owner gets: "Mom $185, Dad $60, Leo $32". No login.

1. SET UP THE APP
- Change the app id to com.kavaup.porchtill on both platforms with the change_app_package_name
  package (dev dependency), display name Porchtill, Android minSdk 24. Keys are already in .env.
- App icon from assets/branding with flutter_launcher_icons (adaptive background #1E2A4A).

2. THE BACKEND (AppAmbit)
- PorchtillDb linked to BOTH apps: sales, members, owners, items (spec §5).
- Cloud Code on both apps, HTTP trigger with the same name: sale, owners, items, sell, undo,
  summary. Every function checks the device is a member of the sale. Item numbers are assigned in
  the cloud. sell is ONE conditional update: if the item is no longer available it answers
  ALREADY_SOLD with who sold it.
- Unit tests against a real in-memory SQLite, including two sells of the same item at the same
  time (exactly one wins). Then run it for real with two test devices: same sale by code, the
  double sell, the summary adding up to the total, and delete the test data.

3. THE APP (Flutter)
- No state-management packages: ChangeNotifier controllers + ListenableBuilder, no setState for
  app data. Every AppAmbit call in lib/core/appambit/. Rules in plain Dart, tested.
- Theme tokens from DESIGN.md in lib/core/theme/. Rubik is already in assets/fonts.
- Start → Start a sale (code, owners with sticker colors) or Join with a code. Tab bar: Items,
  + (new item), Summary. Items: live total card, search by number or name, Available / Sold
  filters, Sold with a 5-second Undo, "Already sold by Leo", Undo sale on sold items. Every
  screen matching its PNG. Items and the total refresh every 5 seconds.
- Long-press the sale name calls AppAmbitSdk.generateTestCrash (for the crash demo).
- No internet: "No connection" banner with Retry on every screen. Analytics events from spec §8.

4. PROVE IT
- flutter analyze clean, flutter test and node --test green.
- Real test on a real iPhone and a real Android phone: the Android joins the iPhone's sale with
  the code, both see the same total, both tap Sold on the same lamp at the same time — only one
  goes through and the other shows "Already sold by…" — and the summary adds up. Then trigger the
  test crash on each phone and check it shows up in Diagnostics.

End with a table "What the agent did": AppAmbit | Porchtill app, with counts. Commit on dev.
```
