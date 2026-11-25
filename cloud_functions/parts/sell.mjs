
// ---- this function
// In:  { device_id, sale_id, item_id }
// Out: { ok, item, total_cents } · { ok: false, error: "ALREADY_SOLD", sold_by_name, seconds_ago, item, total_cents }
// Sold only once: ONE conditional UPDATE. Two phones can tap at the same instant; the database lets
// exactly one of them change the row, and the other finds it already sold.
export const handler = async (ctx) => {
  const e = await enter(ctx);
  if (e.error) return e.error;
  const { saleId, deviceId, me, body } = e;
  if (!validId(body.item_id)) return BAD;
  const upd = await ctx.appambit.db(
    `UPDATE items SET status = 'sold', sold_by = ?, sold_by_name = ?, sold_at = ${NOW}
      WHERE id = ? AND sale_id = ? AND status = 'available'`,
    [deviceId, me.name, body.item_id, saleId]);
  if (written(upd) > 0) {
    const item = await oneItem(ctx, saleId, body.item_id, deviceId);
    return { ok: true, item, total_cents: (await totals(ctx, saleId)).total_cents };
  }
  const [r] = await q(ctx,
    `SELECT sold_by_name, CAST(ROUND((julianday('now') - julianday(sold_at)) * 86400) AS INTEGER) AS seconds_ago
       FROM items WHERE id = ? AND sale_id = ?`, [body.item_id, saleId]);
  if (!r) return MISSING;
  return {
    ok: false,
    error: 'ALREADY_SOLD',
    sold_by_name: r.sold_by_name,
    seconds_ago: Math.max(0, Number(r.seconds_ago ?? 0)),
    item: await oneItem(ctx, saleId, body.item_id, deviceId),
    total_cents: (await totals(ctx, saleId)).total_cents,
  };
};
