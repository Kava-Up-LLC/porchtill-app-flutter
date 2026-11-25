
// ---- this function
// In:  { device_id, action: "create" | "peek" | "join" | "get", name?, my_name?, owners?, code?, sale_id? }
// create → { ok, sale_id, code }        peek → { ok, name, started_by, members, items }
// join   → { ok, sale_id }              get  → { ok, sale, members, owners, total_cents, sold, count }

// No 0/O/1/I/L: a code read out loud in a driveway must not be misheard.
const ALPHABET = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';
export const newCode = () => {
  let s = '';
  for (let i = 0; i < 6; i++) s += ALPHABET[Math.floor(Math.random() * ALPHABET.length)];
  return s;
};
// "r7k 2q9" → "R7K2Q9", or null when it can't be a code.
export const normalizeCode = (v) => {
  if (typeof v !== 'string') return null;
  const c = v.replace(/[\s-]/g, '').toUpperCase();
  return c.length === 6 && [...c].every((ch) => ALPHABET.includes(ch)) ? c : null;
};

const saleByCode = async (ctx, code) =>
  (await q(ctx, 'SELECT id, name, created_by FROM sales WHERE code = ?', [code]))[0] ?? null;

const create = async (ctx, deviceId, body) => {
  const name = body.name == null || String(body.name).trim() === '' ? 'Garage sale' : str(body.name, 30);
  const myName = str(body.my_name, 20);
  const owners = body.owners ?? [];
  if (!name || !myName || !Array.isArray(owners) || owners.length > MAX_OWNERS) return BAD;
  const clean = [];
  for (const o of owners) {
    const n = str(o?.name, 20);
    const c = color(o?.color);
    if (!n || !c) return BAD;
    if (clean.some((x) => x.name.toLowerCase() === n.toLowerCase() || x.color === c)) return BAD;
    clean.push({ name: n, color: c });
  }

  const saleId = randomUUID();
  let code = null;
  for (let attempt = 0; attempt < 10 && !code; attempt++) {
    const candidate = newCode();
    const ins = await ctx.appambit.db(
      `INSERT INTO sales (id, code, name, created_by, created_at)
       SELECT ?, ?, ?, ?, ${NOW} WHERE NOT EXISTS (SELECT 1 FROM sales WHERE code = ?)`,
      [saleId, candidate, name, deviceId, candidate]);
    if (written(ins) > 0) code = candidate;
  }
  if (!code) throw new Error('could not find a free sale code');

  await ctx.appambit.db(
    `INSERT INTO members (sale_id, device_id, name, joined_at) VALUES (?, ?, ?, ${NOW})`,
    [saleId, deviceId, myName]);
  for (const o of clean) await addOwner(ctx, saleId, o.name, o.color);
  return { ok: true, sale_id: saleId, code };
};

const peek = async (ctx, body) => {
  const code = normalizeCode(body.code);
  if (!code) return BAD;
  const sale = await saleByCode(ctx, code);
  if (!sale) return MISSING;
  const [starter] = await q(ctx, 'SELECT name FROM members WHERE sale_id = ? AND device_id = ?', [sale.id, sale.created_by]);
  const [{ n: members }] = await q(ctx, 'SELECT COUNT(*) AS n FROM members WHERE sale_id = ?', [sale.id]);
  const [{ n: items }] = await q(ctx, 'SELECT COUNT(*) AS n FROM items WHERE sale_id = ?', [sale.id]);
  return { ok: true, name: sale.name, started_by: starter?.name ?? null, members: Number(members), items: Number(items) };
};

const join = async (ctx, deviceId, body) => {
  const code = normalizeCode(body.code);
  const myName = str(body.my_name, 20);
  if (!code || !myName) return BAD;
  const sale = await saleByCode(ctx, code);
  if (!sale) return MISSING;
  // Re-joining (a new phone name, or the app reinstalled) only updates the name.
  await ctx.appambit.db(
    `INSERT INTO members (sale_id, device_id, name, joined_at) VALUES (?, ?, ?, ${NOW})
     ON CONFLICT (sale_id, device_id) DO UPDATE SET name = excluded.name`,
    [sale.id, deviceId, myName]);
  return { ok: true, sale_id: sale.id };
};

const get = async (ctx, deviceId, body) => {
  if (!validId(body.sale_id)) return BAD;
  if (!(await member(ctx, body.sale_id, deviceId))) return NOT_MEMBER;
  const [sale] = await q(ctx, 'SELECT id, name, code FROM sales WHERE id = ?', [body.sale_id]);
  if (!sale) return MISSING;
  const members = await q(ctx, 'SELECT name FROM members WHERE sale_id = ? ORDER BY joined_at, rowid', [sale.id]);
  const owners = await ownerList(ctx, sale.id);
  const t = await totals(ctx, sale.id);
  return {
    ok: true,
    sale: { id: sale.id, name: sale.name, code: sale.code },
    members: members.map((m) => ({ name: m.name })),
    owners,
    total_cents: t.total_cents,
    sold: t.sold,
    count: t.count,
  };
};

export const handler = async (ctx) => {
  const body = input(ctx);
  const deviceId = body.device_id;
  if (!validId(deviceId)) return BAD;
  switch (body.action) {
    case 'create': return create(ctx, deviceId, body);
    case 'peek': return peek(ctx, body);
    case 'join': return join(ctx, deviceId, body);
    case 'get': return get(ctx, deviceId, body);
    default: return BAD;
  }
};
