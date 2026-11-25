# Cloud Code — Porchtill

Six functions on AppAmbit Cloud Code, deployed to **both** apps (**Porchtill - App - iOS** and **Porchtill - App - Android**)
with an HTTP trigger of the same name. Both apps share the database **PorchtillDb**, so an iPhone and an Android phone
see the same sale.

| Function | In | Out |
|---|---|---|
| `sale` | `{ device_id, action: "create" \| "peek" \| "join" \| "get", name?, my_name?, owners?, code?, sale_id? }` | `create` `{ ok, sale_id, code }` · `peek` `{ ok, name, started_by, members, items }` · `join` `{ ok, sale_id }` · `get` `{ ok, sale, members, owners, total_cents, sold, count }` |
| `owners` | `{ device_id, sale_id, action: "add", name, color }` | `{ ok, owners }` · `DUPLICATE` |
| `items` | `{ device_id, sale_id, action: "list" \| "add" \| "next_number", q?, filter?, title?, price_cents?, owner_id? }` | `list` `{ ok, items, counts, total_cents }` · `add` `{ ok, item }` · `next_number` `{ ok, number }` |
| `sell` | `{ device_id, sale_id, item_id }` | `{ ok, item, total_cents }` · `{ ok: false, error: "ALREADY_SOLD", sold_by_name, seconds_ago, item, total_cents }` |
| `undo` | `{ device_id, sale_id, item_id }` | `{ ok, item, total_cents }` |
| `summary` | `{ device_id, sale_id }` | `{ ok, total_cents, sold, left, owners: [{ name, color, cents, items }], sum_check_cents }` |

Errors: `{ ok: false, error: "BAD_INPUT" | "NOT_FOUND" | "NOT_MEMBER" | "DUPLICATE" | "ALREADY_SOLD" }`.

- **The phone never writes to the database.** Every function takes the phone's `device_id`; every function but `sale`
  (create / peek / join) answers `NOT_MEMBER` unless that phone is a member of the sale.
- **Sold only once:** `sell` is ONE conditional `UPDATE … WHERE status = 'available'`. If it changes no row, someone
  else was first: the answer is `ALREADY_SOLD` with who sold it and how many seconds ago (database clock).
- **Item numbers** are picked inside the `INSERT` (`COALESCE(MAX(number), 0) + 1`), never by the phone.
  `UNIQUE(sale_id, number)` catches a tie between two phones; the loser tries once more.
- **Owners:** name unique per sale (any case), one of the 7 sticker colors, each color once, at most 7.
- **Codes:** 6 characters from `ABCDEFGHJKMNPQRSTUVWXYZ23456789` (no 0/O/1/I/L); joining ignores case and spaces.
- All times come from the database clock.

## Files

- `_shared.mjs` + `parts/<name>.mjs` → `node cloud_functions/make.mjs` writes the six deployable single files
  (`sale.mjs`, `owners.mjs`, …). Cloud Code deploys one file per function, so the shared helpers live in each.
  Edit the parts, never the generated files.
- `schema.sql` — run once in the PorchtillDb SQL editor.
- `fake_ctx.mjs` — a ctx like AppAmbit's over a real in-memory SQLite (every query yields, so `Promise.all` interleaves
  like two phones).

## Tests

```bash
node --test cloud_functions/*.test.mjs
```

Code format and uniqueness, join by code ignoring case/spaces, non-members refused by every function, numbers per
sale (also with 10 parallel adds), **two `sell` calls on the same item at once → exactly one ok and one
`ALREADY_SOLD`**, undo then sell again, list search/filters/counts, summary per owner adding up to the total, bad input.
