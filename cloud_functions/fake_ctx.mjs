// Test helper: a ctx like AppAmbit's, backed by a real in-memory SQLite with PorchtillDb's schema.
// Rows come back positional with their column names, the way Cloud Code hands them over.
import { DatabaseSync } from 'node:sqlite';
import { readFileSync } from 'node:fs';

const here = new URL('.', import.meta.url);
export const SCHEMA = readFileSync(new URL('schema.sql', here), 'utf8');

export const newDb = () => {
  const db = new DatabaseSync(':memory:');
  db.exec(SCHEMA);
  return db;
};

const run = (db, sql, params = []) => {
  const st = db.prepare(sql);
  if (/^\s*(select|with)/i.test(sql)) {
    const out = st.all(...params);
    const columns = out.length ? Object.keys(out[0]) : [];
    return { columns, rows: out.map((r) => columns.map((c) => r[c])), rows_read: out.length, rows_written: 0 };
  }
  const info = st.run(...params);
  return { columns: [], rows: [], rows_read: 0, rows_written: Number(info.changes) };
};

export const fakeCtx = ({ db = newDb(), body = {} } = {}) => ({
  db,
  ctx: {
    req: { body },
    consumer: null,
    env: {},
    secrets: {},
    log: () => {},
    appambit: {
      // A real network hop: every query yields, so two calls in Promise.all interleave like two phones.
      db: async (sql, params = []) => {
        await new Promise((r) => setImmediate(r));
        return { results: [run(db, sql, params)] };
      },
    },
  },
});
