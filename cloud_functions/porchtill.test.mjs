// node --test cloud_functions/*.test.mjs
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { fakeCtx, newDb } from './fake_ctx.mjs';
import * as sale from './sale.mjs';
import * as owners from './owners.mjs';
import * as items from './items.mjs';
import * as sell from './sell.mjs';
import * as undo from './undo.mjs';
import * as summary from './summary.mjs';

const call = (fn, db, body) => fn.handler(fakeCtx({ db, body }).ctx);
const MOM = 'device-mom-00000001';
const LEO = 'device-leo-00000002';
const DAD = 'device-dad-00000003';
const STRANGER = 'device-xxx-00000009';
const PINK = '#F28AB2', BLUE = '#6AA5F2', YELLOW = '#F6C445', GREEN = '#6ECF97';

// Mom starts "Saturday sale" with Mom, Dad and Leo as owners; Leo joins from his phone.
const setup = async (db = newDb()) => {
  const s = await call(sale, db, {
    device_id: MOM, action: 'create', name: 'Saturday sale', my_name: 'Mom',
    owners: [{ name: 'Mom', color: PINK }, { name: 'Dad', color: BLUE }, { name: 'Leo', color: YELLOW }],
  });
  assert.equal(s.ok, true);
  await call(sale, db, { device_id: LEO, action: 'join', code: s.code, my_name: 'Leo' });
  const g = await call(sale, db, { device_id: MOM, action: 'get', sale_id: s.sale_id });
  const owner = Object.fromEntries(g.owners.map((o) => [o.name, o.id]));
  return { db, saleId: s.sale_id, code: s.code, owner };
};
const addItem = (db, saleId, title, cents, ownerId, device = MOM) =>
  call(items, db, { device_id: device, sale_id: saleId, action: 'add', title, price_cents: cents, owner_id: ownerId });

test('sale code: 6 characters, never 0/O/1/I/L, unique', async () => {
  for (let i = 0; i < 2000; i++) assert.match(sale.newCode(), /^[ABCDEFGHJKMNPQRSTUVWXYZ2-9]{6}$/);
  const db = newDb();
  const codes = new Set();
  for (let i = 0; i < 30; i++) {
    const s = await call(sale, db, { device_id: MOM, action: 'create', my_name: 'Mom' });
    assert.equal(s.ok, true);
    codes.add(s.code);
  }
  assert.equal(codes.size, 30);
  assert.equal(db.prepare('SELECT COUNT(DISTINCT code) AS n FROM sales').get().n, 30);
});

test('create: the starter is a member, owners get their colors, empty sale name = Garage sale', async () => {
  const { db, saleId } = await setup();
  const g = await call(sale, db, { device_id: MOM, action: 'get', sale_id: saleId });
  assert.equal(g.sale.name, 'Saturday sale');
  assert.deepEqual(g.owners.map((o) => [o.name, o.color]), [['Mom', PINK], ['Dad', BLUE], ['Leo', YELLOW]]);
  assert.deepEqual(g.members.map((m) => m.name), ['Mom', 'Leo']);
  assert.equal(g.total_cents, 0);
  const other = await call(sale, db, { device_id: DAD, action: 'create', name: '  ', my_name: 'Dad' });
  const g2 = await call(sale, db, { device_id: DAD, action: 'get', sale_id: other.sale_id });
  assert.equal(g2.sale.name, 'Garage sale');
});

test('peek and join by code ignore case and spaces', async () => {
  const { db, code, saleId, owner } = await setup();
  await addItem(db, saleId, 'Brass table lamp', 1500, owner.Mom);
  const messy = `${code.slice(0, 3).toLowerCase()} ${code.slice(3).toLowerCase()}`;
  const p = await call(sale, db, { device_id: DAD, action: 'peek', code: messy });
  assert.deepEqual(p, { ok: true, name: 'Saturday sale', started_by: 'Mom', members: 2, items: 1 });
  const j = await call(sale, db, { device_id: DAD, action: 'join', code: messy, my_name: 'Dad' });
  assert.deepEqual(j, { ok: true, sale_id: saleId });
  // Re-joining only updates the name.
  await call(sale, db, { device_id: DAD, action: 'join', code, my_name: 'Papa' });
  const g = await call(sale, db, { device_id: DAD, action: 'get', sale_id: saleId });
  assert.deepEqual(g.members.map((m) => m.name), ['Mom', 'Leo', 'Papa']);
  assert.equal((await call(sale, db, { device_id: DAD, action: 'peek', code: 'ZZZ222' })).error, 'NOT_FOUND');
  assert.equal((await call(sale, db, { device_id: DAD, action: 'peek', code: 'R0K1Q9' })).error, 'BAD_INPUT');
});

test('non-members are refused by every function', async () => {
  const { db, saleId, owner } = await setup();
  const { item } = await addItem(db, saleId, 'Lamp', 1500, owner.Mom);
  const base = { device_id: STRANGER, sale_id: saleId };
  const answers = [
    await call(sale, db, { ...base, action: 'get' }),
    await call(owners, db, { ...base, action: 'add', name: 'Eve', color: GREEN }),
    await call(items, db, { ...base, action: 'list' }),
    await call(items, db, { ...base, action: 'add', title: 'X', price_cents: 100, owner_id: owner.Mom }),
    await call(items, db, { ...base, action: 'next_number' }),
    await call(sell, db, { ...base, item_id: item.id }),
    await call(undo, db, { ...base, item_id: item.id }),
    await call(summary, db, base),
  ];
  for (const a of answers) assert.deepEqual(a, { ok: false, error: 'NOT_MEMBER' });
  assert.equal(db.prepare("SELECT status FROM items WHERE id = ?").get(item.id).status, 'available');
});

test('owners: duplicate names (any case), taken colors and an 8th owner are refused', async () => {
  const { db, saleId } = await setup();
  const add = (name, color) => call(owners, db, { device_id: LEO, sale_id: saleId, action: 'add', name, color });
  assert.deepEqual(await add('mom', GREEN), { ok: false, error: 'DUPLICATE' });
  assert.equal((await add('Grandma', PINK)).error, 'BAD_INPUT');
  const g = await add('Grandma', GREEN);
  assert.equal(g.ok, true);
  assert.deepEqual(g.owners.map((o) => o.name), ['Mom', 'Dad', 'Leo', 'Grandma']);
  await add('Ana', '#B79AF2');
  await add('Bo', '#F5A25D');
  assert.equal((await add('Cy', '#5CC8C8')).ok, true);
  assert.equal((await add('Di', '#5CC8C8')).error, 'BAD_INPUT');
  assert.equal(db.prepare('SELECT COUNT(*) AS n FROM owners WHERE sale_id = ?').get(saleId).n, 7);
});

test('numbers go 1, 2, 3 per sale; two sales do not share them; parallel adds never collide', async () => {
  const { db, saleId, owner } = await setup();
  const a = await addItem(db, saleId, 'Lamp', 1500, owner.Mom);
  const b = await addItem(db, saleId, 'Rod', 2000, owner.Dad, LEO);
  assert.deepEqual([a.item.number, b.item.number], [1, 2]);
  assert.equal((await call(items, db, { device_id: MOM, sale_id: saleId, action: 'next_number' })).number, 3);
  const other = await call(sale, db, { device_id: DAD, action: 'create', my_name: 'Dad', owners: [{ name: 'Dad', color: BLUE }] });
  const og = await call(sale, db, { device_id: DAD, action: 'get', sale_id: other.sale_id });
  assert.equal((await addItem(db, other.sale_id, 'Book', 100, og.owners[0].id, DAD)).item.number, 1);
  const many = await Promise.all(Array.from({ length: 10 }, (_, i) => addItem(db, saleId, `Thing ${i}`, 100, owner.Leo, i % 2 ? MOM : LEO)));
  const numbers = many.map((r) => r.item.number).sort((x, y) => x - y);
  assert.deepEqual(numbers, [3, 4, 5, 6, 7, 8, 9, 10, 11, 12]);
});

test('two sells of the same item at the same time: exactly one wins, the other gets ALREADY_SOLD', async () => {
  const { db, saleId, owner } = await setup();
  const { item } = await addItem(db, saleId, 'Brass table lamp', 1500, owner.Mom);
  const [a, b] = await Promise.all([
    call(sell, db, { device_id: MOM, sale_id: saleId, item_id: item.id }),
    call(sell, db, { device_id: LEO, sale_id: saleId, item_id: item.id }),
  ]);
  const wins = [a, b].filter((r) => r.ok);
  const lost = [a, b].filter((r) => !r.ok);
  assert.equal(wins.length, 1);
  assert.equal(lost.length, 1);
  assert.equal(lost[0].error, 'ALREADY_SOLD');
  assert.equal(lost[0].sold_by_name, wins[0].item.sold_by_name);
  assert.ok(lost[0].seconds_ago >= 0 && lost[0].seconds_ago < 5);
  assert.equal(wins[0].total_cents, 1500);
  assert.equal(lost[0].total_cents, 1500);
  assert.equal(wins[0].item.sold_by_me, true);
  assert.equal(lost[0].item.sold_by_me, false);
  assert.match(wins[0].item.sold_at, /^\d{4}-\d\d-\d\dT\d\d:\d\d:\d\d\.\d{3}Z$/);
});

test('already sold says who and how long ago', async () => {
  const { db, saleId, owner } = await setup();
  const { item } = await addItem(db, saleId, 'Brass table lamp', 1500, owner.Mom);
  await call(sell, db, { device_id: LEO, sale_id: saleId, item_id: item.id });
  db.prepare("UPDATE items SET sold_at = strftime('%Y-%m-%d %H:%M:%f','now','-8 seconds') WHERE id = ?").run(item.id);
  const r = await call(sell, db, { device_id: MOM, sale_id: saleId, item_id: item.id });
  assert.equal(r.error, 'ALREADY_SOLD');
  assert.equal(r.sold_by_name, 'Leo');
  assert.equal(r.seconds_ago, 8);
});

test('undo, then sell again works; undoing an available item changes nothing', async () => {
  const { db, saleId, owner } = await setup();
  const { item } = await addItem(db, saleId, 'Skateboard', 1800, owner.Leo);
  await call(sell, db, { device_id: LEO, sale_id: saleId, item_id: item.id });
  const u = await call(undo, db, { device_id: MOM, sale_id: saleId, item_id: item.id });
  assert.equal(u.ok, true);
  assert.equal(u.item.status, 'available');
  assert.equal(u.item.sold_by_name, null);
  assert.equal(u.total_cents, 0);
  const again = await call(undo, db, { device_id: MOM, sale_id: saleId, item_id: item.id });
  assert.equal(again.ok, true);
  assert.equal(again.item.status, 'available');
  const s = await call(sell, db, { device_id: MOM, sale_id: saleId, item_id: item.id });
  assert.equal(s.ok, true);
  assert.equal(s.item.sold_by_name, 'Mom');
  assert.equal(s.total_cents, 1800);
});

test('list: search by exact number or title, filters with counts', async () => {
  const { db, saleId, owner } = await setup();
  const titles = ['Kids books', 'Toolbox', 'Brass table lamp', 'Lamp shade', 'Fishing rod', '100% cotton shirt'];
  const added = [];
  for (const t of titles) added.push((await addItem(db, saleId, t, 500, owner.Dad)).item);
  await call(sell, db, { device_id: LEO, sale_id: saleId, item_id: added[1].id });
  await call(sell, db, { device_id: MOM, sale_id: saleId, item_id: added[2].id });
  const list = (extra) => call(items, db, { device_id: MOM, sale_id: saleId, action: 'list', ...extra });

  const all = await list({});
  assert.deepEqual(all.items.map((i) => i.number), [1, 2, 3, 4, 5, 6]);
  assert.deepEqual(all.counts, { all: 6, available: 4, sold: 2 });
  assert.equal(all.total_cents, 1000);
  assert.deepEqual((await list({ q: '3' })).items.map((i) => i.title), ['Brass table lamp']);
  assert.deepEqual((await list({ q: '#3' })).items.map((i) => i.number), [3]);
  assert.deepEqual((await list({ q: 'LAMP' })).items.map((i) => i.number), [3, 4]);
  assert.deepEqual((await list({ q: '100%' })).items.map((i) => i.number), [6]);
  assert.deepEqual((await list({ q: '%' })).items.map((i) => i.number), [6]);
  assert.deepEqual((await list({ filter: 'available' })).items.map((i) => i.number), [1, 4, 5, 6]);
  const sold = await list({ filter: 'sold' });
  assert.deepEqual(sold.items.map((i) => i.number), [3, 2]);
  assert.deepEqual(sold.items.map((i) => i.sold_by_name), ['Mom', 'Leo']);
  assert.deepEqual(sold.items.map((i) => i.sold_by_me), [true, false]);
  assert.deepEqual(sold.items[0].owner, { id: owner.Dad, name: 'Dad', color: BLUE });
});

test('summary per owner adds up to the total, largest first, $0 owners included', async () => {
  const { db, saleId, owner } = await setup();
  await call(owners, db, { device_id: MOM, sale_id: saleId, action: 'add', name: 'Grandma', color: GREEN });
  const plan = [['Mom', 18500, 3], ['Dad', 6000, 2], ['Leo', 3200, 4]];
  for (const [name, cents, n] of plan) {
    for (let i = 0; i < n; i++) {
      const share = i === n - 1 ? cents - Math.floor(cents / n) * (n - 1) : Math.floor(cents / n);
      const { item } = await addItem(db, saleId, `${name} ${i}`, share, owner[name]);
      await call(sell, db, { device_id: LEO, sale_id: saleId, item_id: item.id });
    }
  }
  await addItem(db, saleId, 'Unsold vase', 999, owner.Mom);
  const s = await call(summary, db, { device_id: MOM, sale_id: saleId });
  assert.equal(s.ok, true);
  assert.equal(s.total_cents, 27700);
  assert.equal(s.sum_check_cents, s.total_cents);
  assert.equal(s.sold, 9);
  assert.equal(s.left, 1);
  assert.deepEqual(s.owners.map((o) => [o.name, o.cents, o.items]),
    [['Mom', 18500, 3], ['Dad', 6000, 2], ['Leo', 3200, 4], ['Grandma', 0, 0]]);
});

test('bad input is rejected', async () => {
  const { db, saleId, owner } = await setup();
  const bad = { ok: false, error: 'BAD_INPUT' };
  assert.deepEqual(await call(sale, db, { action: 'create', my_name: 'Mom' }), bad);
  assert.deepEqual(await call(sale, db, { device_id: MOM, action: 'create', my_name: '' }), bad);
  assert.deepEqual(await call(sale, db, { device_id: MOM, action: 'create', my_name: 'x'.repeat(21) }), bad);
  assert.deepEqual(await call(sale, db, { device_id: MOM, action: 'create', my_name: 'Mom', name: 'x'.repeat(31) }), bad);
  assert.deepEqual(await call(sale, db, { device_id: MOM, action: 'create', my_name: 'Mom', owners: [{ name: 'A', color: '#000000' }] }), bad);
  assert.deepEqual(await call(sale, db, { device_id: MOM, action: 'join', code: 'ABC', my_name: 'Mom' }), bad);
  assert.deepEqual(await call(sale, db, { device_id: MOM, action: 'nope' }), bad);
  const add = (extra) => call(items, db, { device_id: MOM, sale_id: saleId, action: 'add', title: 'Lamp', price_cents: 100, owner_id: owner.Mom, ...extra });
  assert.deepEqual(await add({ title: '' }), bad);
  assert.deepEqual(await add({ title: 'x'.repeat(41) }), bad);
  assert.deepEqual(await add({ price_cents: 0 }), bad);
  assert.deepEqual(await add({ price_cents: 10000000 }), bad);
  assert.deepEqual(await add({ price_cents: 1.5 }), bad);
  assert.deepEqual(await add({ price_cents: '100' }), bad);
  assert.deepEqual(await add({ owner_id: 'unknown-owner-id' }), { ok: false, error: 'NOT_FOUND' });
  assert.deepEqual(await call(items, db, { device_id: MOM, sale_id: saleId, action: 'list', filter: 'gone' }), bad);
  assert.deepEqual(await call(sell, db, { device_id: MOM, sale_id: saleId, item_id: 'unknown-item-id' }), { ok: false, error: 'NOT_FOUND' });
  assert.equal(db.prepare('SELECT COUNT(*) AS n FROM items').get().n, 0);
});
