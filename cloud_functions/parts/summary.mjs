
// ---- this function
// In:  { device_id, sale_id }
// Out: { ok, total_cents, sold, left, owners: [{ name, color, cents, items }], sum_check_cents }
// Owners largest first; an owner with nothing sold is there with 0. sum_check_cents must equal total_cents.
export const handler = async (ctx) => {
  const e = await enter(ctx);
  if (e.error) return e.error;
  const { saleId } = e;
  const owners = await q(ctx,
    `SELECT o.name, o.color,
            COALESCE(SUM(CASE WHEN i.status = 'sold' THEN i.price_cents ELSE 0 END), 0) AS cents,
            COALESCE(SUM(CASE WHEN i.status = 'sold' THEN 1 ELSE 0 END), 0) AS items
       FROM owners o LEFT JOIN items i ON i.owner_id = o.id AND i.sale_id = o.sale_id
      WHERE o.sale_id = ?
      GROUP BY o.id
      ORDER BY cents DESC, o.created_at, o.rowid`, [saleId]);
  const t = await totals(ctx, saleId);
  const list = owners.map((o) => ({ name: o.name, color: o.color, cents: Number(o.cents), items: Number(o.items) }));
  return {
    ok: true,
    total_cents: t.total_cents,
    sold: t.sold,
    left: t.count - t.sold,
    owners: list,
    sum_check_cents: list.reduce((s, o) => s + o.cents, 0),
  };
};
