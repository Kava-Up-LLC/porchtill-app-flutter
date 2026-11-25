
// ---- this function
// In:  { device_id, sale_id, action: "list" | "add" | "next_number", q?, filter?, title?, price_cents?, owner_id? }
// list → { ok, items, counts: { all, available, sold }, total_cents }
// add  → { ok, item }          next_number → { ok, number } (a preview: the real one is set on add)

const FILTERS = { all: '', available: "AND i.status = 'available'", sold: "AND i.status = 'sold'" };

const list = async (ctx, saleId, deviceId, body) => {
  const filter = body.filter ?? 'all';
  if (!(filter in FILTERS)) return BAD;
  const text = typeof body.q === 'string' ? body.q.trim() : '';
  if (text.length > 40) return BAD;
  let where = '';
  const params = [saleId];
  if (/^#?\d+$/.test(text)) {
    // The number on the sticker: an exact match.
    where = 'AND i.number = ?';
    params.push(Number(text.replace('#', '')));
  } else if (text) {
    where = "AND i.title LIKE ? ESCAPE '\\'";
    params.push(`%${text.replace(/[\\%_]/g, (m) => `\\${m}`)}%`);
  }
  // Sold: who sold what, newest first (design/screens/11). Everything else: by sticker number.
  const order = filter === 'sold' ? 'i.sold_at DESC, i.number DESC' : 'i.number';
  const found = await q(ctx, `${ITEM_SELECT} WHERE i.sale_id = ? ${FILTERS[filter]} ${where} ORDER BY ${order}`, params);
  const t = await totals(ctx, saleId);
  return {
    ok: true,
    items: found.map((r) => toItem(r, deviceId)),
    counts: { all: t.count, available: t.count - t.sold, sold: t.sold },
    total_cents: t.total_cents,
  };
};

const nextNumber = async (ctx, saleId) => {
  const [{ n }] = await q(ctx, 'SELECT COALESCE(MAX(number), 0) + 1 AS n FROM items WHERE sale_id = ?', [saleId]);
  return { ok: true, number: Number(n) };
};

const add = async (ctx, saleId, deviceId, body) => {
  const title = str(body.title, 40);
  const price = body.price_cents;
  if (!title || !isInt(price, 1, 9999999) || !validId(body.owner_id)) return BAD;
  const [owner] = await q(ctx, 'SELECT id FROM owners WHERE id = ? AND sale_id = ?', [body.owner_id, saleId]);
  if (!owner) return MISSING;
  const id = randomUUID();
  // The number is picked inside the insert, never by the phone; UNIQUE(sale_id, number) catches the
  // rare tie between two phones, and the loser tries once more.
  for (let attempt = 0; attempt < 2; attempt++) {
    try {
      await ctx.appambit.db(
        `INSERT INTO items (id, sale_id, number, title, price_cents, owner_id, status, created_by, created_at)
         SELECT ?, ?, COALESCE(MAX(number), 0) + 1, ?, ?, ?, 'available', ?, ${NOW} FROM items WHERE sale_id = ?`,
        [id, saleId, title, price, owner.id, deviceId, saleId]);
      break;
    } catch (err) {
      if (attempt === 1 || !/unique/i.test(String(err?.message ?? err))) throw err;
    }
  }
  return { ok: true, item: await oneItem(ctx, saleId, id, deviceId) };
};

export const handler = async (ctx) => {
  const e = await enter(ctx);
  if (e.error) return e.error;
  const { saleId, deviceId, body } = e;
  switch (body.action) {
    case 'list': return list(ctx, saleId, deviceId, body);
    case 'add': return add(ctx, saleId, deviceId, body);
    case 'next_number': return nextNumber(ctx, saleId);
    default: return BAD;
  }
};
