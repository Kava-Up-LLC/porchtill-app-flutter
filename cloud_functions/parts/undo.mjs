
// ---- this function
// In:  { device_id, sale_id, item_id }
// Out: { ok, item, total_cents }. Any member can undo; undoing an available item changes nothing.
export const handler = async (ctx) => {
  const e = await enter(ctx);
  if (e.error) return e.error;
  const { saleId, deviceId, body } = e;
  if (!validId(body.item_id)) return BAD;
  await ctx.appambit.db(
    `UPDATE items SET status = 'available', sold_by = NULL, sold_by_name = NULL, sold_at = NULL
      WHERE id = ? AND sale_id = ? AND status = 'sold'`,
    [body.item_id, saleId]);
  const item = await oneItem(ctx, saleId, body.item_id, deviceId);
  if (!item) return MISSING;
  return { ok: true, item, total_cents: (await totals(ctx, saleId)).total_cents };
};
