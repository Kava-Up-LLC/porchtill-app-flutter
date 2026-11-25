# DESIGN.md — Porchtill · "Dot Stickers"

The look of Porchtill. Approved on 2026-11-25. Match it; don't redesign it.

- **Screens to copy:** `design/screens/*.png` (390×844 pt, rendered at 2x). They are the source of truth for layout.
  If this file and a screen disagree, the screen wins — and say so.
- **Live canvas:** https://claude.ai/artifact/LexpKWouGUzkgYVtn1F4wW
- **App icon:** `assets/branding/icon.png` (iOS + Android legacy) and `assets/branding/icon_foreground.png` (Android
  adaptive foreground, background `#1E2A4A`). Logo 1 "Casa etiqueta": a price tag shaped like a house.
- Sample data in the screens (Saturday sale, Mom, Dad, Leo, $277…) is only for the mockups.

## 1. Idea

At a garage sale every item wears a round colored price sticker. Porchtill does the same: **every owner gets a sticker
color**, and every item is a colored dot with its number (`#12`). You see whose item it is without reading. One navy
card answers "how much have we made?" live on every phone. Big numbers, few words, nothing flashy.

## 2. Color

| Token | Hex | Use |
|---|---|---|
| `bg` | `#EEF0F2` | Screen background (light driveway grey). |
| `surface` | `#FFFFFF` | Cards, rows, inputs, tab bar, round buttons. |
| `ink` | `#14161A` | Main text; active tab pill; dark buttons ("Got it", Share). |
| `muted` | `#5B616B` | Secondary text, inactive icons. 5.4:1 on `bg`. |
| `line` | `#DDE1E6` | Dividers, outlines of unselected chips/tiles, inactive tab circles. |
| `orange` | `#C2410C` | **Primary actions only**: main buttons, `+`, "Sold" outline, Retry. White on it 5.2:1. |
| `orangeText` | `#9A3412` | Orange text ("Sold" label, links). |
| `orangeTint` | `#FCEBDD` | Icon circles (no connection, sale card). |
| `navy` | `#1E2A4A` | The total card ("Made so far" / "Total made") and the snackbar. |
| `navyText` | `#C9D1E6` | Secondary text on `navy`. |
| `yellow` | `#F6C445` | The money number and progress bar on `navy`; "Undo" on the snackbar. |
| `live` | `#5EE6A0` | The small "Live on N phones" dot. |
| `ok` / `okTint` | `#1F7A4D` / `#E3F2EA` | "Sold by…" chips, "Counted once", the summary check line. |

**Owner sticker colors** (in this order for new owners; text on them is `ink`):
Pink `#F28AB2` · Blue `#6AA5F2` · Yellow `#F6C445` · Green `#6ECF97` · Purple `#B79AF2` · Orange `#F5A25D` · Teal `#5CC8C8`.

One shadow for cards and floating things: `0 6 20 rgba(20,22,26,0.06)`. Stickers add `inset 0 -3 0 rgba(0,0,0,0.08)`.

## 3. Type

**Rubik**, bundled in `assets/fonts/` (Regular 400, Medium 500, SemiBold 600, Bold 700; OFL, `assets/fonts/OFL.txt`).
Tabular figures for every number.

| Style | Size / weight | Where |
|---|---|---|
| `display` | 32 / 700, -0.5 letter spacing, 1.15 | Start title. |
| `money` | 44 / 700, -1 | "$277" on the total card (40 on End of day). |
| `code` | 46 / 700, 6 letter spacing | Sale code on "Sale created". |
| `title` | 22–26 / 700 | Sale name, screen titles, sheet titles. |
| `navTitle` | 19 / 700 | Centered title on pushed screens. |
| `body` | 16–17 / 600 | Item titles, owner names, buttons. |
| `bodyRegular` | 15–17 / 400 | Paragraphs, hints. |
| `small` | 13–14 / 500–600 | Owner + price line, chips, counts. |
| `sticker` | 34% of the sticker size / 700 | `#12` inside a sticker. |

Sentence case. No ALL CAPS.

## 4. Shape and spacing

- Side padding **20**. Gap between rows **8**, between sections **12–22**.
- Radius: cards **24**, rows **18**, inputs **18**, code boxes **14**, pills fully round.
- Stickers are circles: 48 in rows, 64 in sheets, 96 in "Already sold", 120 on New item.
- Tap targets ≥ 44×44. Content scrolls under the floating tab bar: leave 110 of bottom padding.

## 5. Components

| Component | Spec |
|---|---|
| **Tab bar** | Floating white pill, left/right 40, bottom 22 + safe area, height 68, radius 34. Three slots: **Items · + · Summary**. Active = `ink` pill 48 high with white icon + label; inactive = 46 circle with 1.5 `line` border and `muted` icon; middle = 52 `orange` circle with white `+` → New item. |
| **Header** | Sale name (22/700) + code chip below it (dashed `line` border, copy icon, tap = copy). Right: overlapping member avatars (30, initial). |
| **Total card** | `navy`, radius 24: "Made so far" + live dot "Live on N phones", `money` in `yellow`, 8px progress bar (`yellow` on 14% white), "41 of 96 items sold". |
| **Search** | White 48 field, search icon, "Search by # or name". |
| **Filter chips** | All · Available · Sold, each with its count. Selected = `ink` fill, white text. |
| **Item row** | White, radius 18: sticker 48 (owner color, `#n`) · title 16/600 (one line, ellipsis) · "Mom's · **$15**" 13 · right: **Sold** button (38 high, 2px `orange` border, `orangeText`) or a sold chip (`okTint`, check, "Leo · 10:42" / "You · now"). Sold rows fade the text to 75%. |
| **Snackbar** | `navy`, radius 18, 56 high, above the tab bar: "**#12 sold** · $15 added" + "Undo" in `yellow` with undo icon. 5 seconds. |
| **Sheet** | White, top radius 30, grabber, dimmed backdrop `rgba(20,22,26,.5)`. Used for Already sold, sold item details, Add owner. |
| **Already sold sheet** | Sticker 96 with an `orange` alert badge, "Already sold by Leo" 26/700, "Brass table lamp · $15 · 8 seconds ago", `okTint` chip "Counted once in the total", `ink` button **Got it**. |
| **Owner chip** | 44 high pill: 26 color dot + name. Selected = 2px `ink` border. "+ Add" / "+ Add owner" dashed. |
| **Code boxes** | 6 boxes 46×58, radius 14, 3 + gap + 3. Focused box 2px `ink`. |
| **Primary button** | Full width minus 20+20, 56 high, `orange`, white 17/600, fixed at the bottom of pushed screens. |
| **Summary row** | Owner avatar 40 (owner color, initial) · name + "22 items sold" · amount 24/700 · progress bar in the owner color. Under the card: `okTint` line "$185 + $60 + $32 = $277". |
| **Alert banner** | White card, `orangeTint` icon circle, "No connection" + "Sales need internet so nothing is sold twice.", `orange` **Retry**. Skeletons below. |

Icons: the built-in `Icons.*_rounded` set: list, add, pie_chart, arrow_back_ios_new, search, content_copy, ios_share,
warning_amber, undo, wifi_off, person, sell, check. Size 20–22.

## 6. Screens

| # | File | Screen | Key points |
|---|---|---|---|
| 1 | `01_start.png` | Start | Sticker collage, "Run your garage sale together", **Start a sale** / **Join with a code**. |
| 2 | `02_join.png` | Join a sale | 6 code boxes, "Your name", preview card of the sale found (name, who started it, people, items), **Join sale**. |
| 3 | `03_sale_created.png` | New sale | Big code with Copy / Share, "Who has things to sell?" owner chips + "Add owner", **Start adding items**. |
| 4 | `04_add_owner.png` | Add owner (sheet) | Name, sticker color (next free one preselected), **Add Grandma**. "They don't need a phone." |
| 5 | `05_items_empty.png` | Items, nothing yet | Total card at $0, two stickers, "Add your first item", **Add item**. |
| 6 | `06_new_item.png` | New item | Big sticker preview in the owner's color with the next number, "Write #97 on the sticker", What is it?, Price, Whose is it?, **Add item #97**. |
| 7 | `07_items.png` | Items | Header · total card · search · filters · rows with **Sold**. |
| 8 | `08_search.png` | Search | Typing "12" finds #12; hint "Type the number on the sticker, or part of the name." |
| 9 | `09_sold_undo.png` | Sold | Row shows "You · now", total went up, navy snackbar with **Undo**. |
| 10 | `10_already_sold.png` | Already sold | The key moment (see the component). |
| 11 | `11_items_sold_filter.png` | Sold filter | Who sold each item and when. |
| 12 | `12_sold_item_undo_sale.png` | Sold item (sheet) | Status, Sold by, When, **Undo sale** + "It goes back to Available and $18 comes off the total." |
| 13 | `13_end_of_day.png` | Summary | Total card, one row per owner, the check line. |
| 14 | `14_no_connection.png` | No connection | Alert banner + skeletons. Same banner on every screen. |

## 7. Motion and feel

- Tapping **Sold**: the button turns into the sold chip and the total counts up to the new amount (300 ms). Light
  haptic. Already sold: a medium haptic and the sheet slides up.
- Lists and the total refresh quietly (no spinner) every 5 seconds; first load uses skeletons.

## 8. Copy

Plain English, short. Buttons say what happens: "Start a sale", "Join sale", "Add item #97", "Sold", "Undo sale",
"Got it". Errors say what happened and what to do. Never "server".
