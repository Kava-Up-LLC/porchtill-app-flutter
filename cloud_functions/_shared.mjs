// The block every Porchtill function carries. Cloud Code deploys one file per function, so this is
// copied verbatim into sale.mjs, owners.mjs, items.mjs, sell.mjs, undo.mjs and summary.mjs by `make.mjs`.
// Edit it here and run `node cloud_functions/make.mjs` — never edit the copies by hand.
import { randomUUID } from 'node:crypto';

// db() answers { results: [{ columns, rows, ... }] } with positional rows. Turn them into objects.
const rows = (res) => {
  const r = res?.results?.[0];
  if (!r) return [];
  return (r.rows ?? []).map((row) =>
    Array.isArray(row) ? Object.fromEntries(r.columns.map((c, i) => [c, row[i]])) : row,
  );
};
const written = (res) => Number(res?.results?.[0]?.rows_written ?? 0);
const input = (ctx) => ctx.req?.body ?? ctx.req ?? ctx.event ?? {};
const q = async (ctx, sql, params = []) => rows(await ctx.appambit.db(sql, params));
// The database clock, never the phone.
const NOW = "strftime('%Y-%m-%d %H:%M:%f','now')";
const iso = (t) => (t ? `${String(t).replace(' ', 'T')}Z` : null);
const BAD = { ok: false, error: 'BAD_INPUT' };
const MISSING = { ok: false, error: 'NOT_FOUND' };
const NOT_MEMBER = { ok: false, error: 'NOT_MEMBER' };
const DUPLICATE = { ok: false, error: 'DUPLICATE' };

// The 7 sticker colors of DESIGN.md §2, in the order new owners get them.
const COLORS = ['#F28AB2', '#6AA5F2', '#F6C445', '#6ECF97', '#B79AF2', '#F5A25D', '#5CC8C8'];
const MAX_OWNERS = COLORS.length;

const validId = (v) => typeof v === 'string' && /^[A-Za-z0-9-]{8,64}$/.test(v);
// A trimmed string of min..max characters, or null when the value isn't one.
const str = (v, max, min = 1) => {
  if (typeof v !== 'string') return null;
  const s = v.trim().replace(/\s+/g, ' ');
  return s.length >= min && s.length <= max ? s : null;
};
const isInt = (v, min, max) => Number.isInteger(v) && v >= min && v <= max;
const color = (v) => (typeof v === 'string' ? COLORS.find((c) => c.toLowerCase() === v.trim().toLowerCase()) ?? null : null);

// This phone's member row in the sale, or null. Every function but `sale` starts here.
const member = async (ctx, saleId, deviceId) =>
  (await q(ctx, 'SELECT device_id, name FROM members WHERE sale_id = ? AND device_id = ?', [saleId, deviceId]))[0] ?? null;

// Reads the common input and checks membership. Answers { error } or { saleId, deviceId, me, body }.
const enter = async (ctx) => {
  const body = input(ctx);
  const { device_id: deviceId, sale_id: saleId } = body;
  if (!validId(deviceId) || !validId(saleId)) return { error: BAD };
  const me = await member(ctx, saleId, deviceId);
  if (!me) return { error: NOT_MEMBER };
  return { saleId, deviceId, me, body };
};

const ITEM_SELECT = `SELECT i.id, i.number, i.title, i.price_cents, i.status, i.sold_by, i.sold_by_name, i.sold_at,
         o.id AS owner_id, o.name AS owner_name, o.color AS owner_color
    FROM items i JOIN owners o ON o.id = i.owner_id`;

const toItem = (r, deviceId) => ({
  id: r.id,
  number: Number(r.number),
  title: r.title,
  price_cents: Number(r.price_cents),
  owner: { id: r.owner_id, name: r.owner_name, color: r.owner_color },
  status: r.status,
  sold_by_name: r.sold_by_name ?? null,
  sold_at: iso(r.sold_at),
  sold_by_me: r.status === 'sold' && r.sold_by === deviceId,
});

const oneItem = async (ctx, saleId, itemId, deviceId) => {
  const [r] = await q(ctx, `${ITEM_SELECT} WHERE i.id = ? AND i.sale_id = ?`, [itemId, saleId]);
  return r ? toItem(r, deviceId) : null;
};

// Sum of the prices of sold items: the one number every phone shows.
const totals = async (ctx, saleId) => {
  const [t] = await q(ctx,
    `SELECT COUNT(*) AS count,
            COALESCE(SUM(CASE WHEN status = 'sold' THEN 1 ELSE 0 END), 0) AS sold,
            COALESCE(SUM(CASE WHEN status = 'sold' THEN price_cents ELSE 0 END), 0) AS total_cents
       FROM items WHERE sale_id = ?`, [saleId]);
  return { count: Number(t.count), sold: Number(t.sold), total_cents: Number(t.total_cents) };
};

const ownerList = async (ctx, saleId) =>
  q(ctx, 'SELECT id, name, color FROM owners WHERE sale_id = ? ORDER BY created_at, rowid', [saleId]);

// Adds one owner in one statement: the name must be new in the sale (any case), the color unused and
// the sale under 7 owners. Answers null when it went in, or the error to send back.
const addOwner = async (ctx, saleId, name, hex) => {
  const ins = await ctx.appambit.db(
    `INSERT INTO owners (id, sale_id, name, color, created_at)
     SELECT ?, ?, ?, ?, ${NOW}
      WHERE (SELECT COUNT(*) FROM owners WHERE sale_id = ?) < ?
        AND NOT EXISTS (SELECT 1 FROM owners WHERE sale_id = ? AND lower(name) = lower(?))
        AND NOT EXISTS (SELECT 1 FROM owners WHERE sale_id = ? AND color = ?)`,
    [randomUUID(), saleId, name, hex, saleId, MAX_OWNERS, saleId, name, saleId, hex]);
  if (written(ins) > 0) return null;
  const [dup] = await q(ctx, 'SELECT 1 AS x FROM owners WHERE sale_id = ? AND lower(name) = lower(?)', [saleId, name]);
  return dup ? DUPLICATE : BAD;
};
