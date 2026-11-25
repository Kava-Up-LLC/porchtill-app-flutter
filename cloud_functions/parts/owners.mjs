
// ---- this function
// In:  { device_id, sale_id, action: "add", name, color }
// Out: { ok, owners: [{ id, name, color }] } · DUPLICATE (name already there) · BAD_INPUT (color taken, 7 owners)
export const handler = async (ctx) => {
  const e = await enter(ctx);
  if (e.error) return e.error;
  const { saleId, body } = e;
  if (body.action !== 'add') return BAD;
  const name = str(body.name, 20);
  const hex = color(body.color);
  if (!name || !hex) return BAD;
  const err = await addOwner(ctx, saleId, name, hex);
  if (err) return err;
  return { ok: true, owners: await ownerList(ctx, saleId) };
};
