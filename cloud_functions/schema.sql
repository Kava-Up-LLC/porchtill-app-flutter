-- PorchtillDb — run once in the AppAmbit SQL editor. Linked to both apps
-- (Porchtill - App - iOS, Porchtill - App - Android), so every phone sees the same sale.
CREATE TABLE IF NOT EXISTS sales (
  id          TEXT PRIMARY KEY,
  code        TEXT NOT NULL UNIQUE,
  name        TEXT NOT NULL,
  created_by  TEXT NOT NULL,
  created_at  TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS members (
  sale_id    TEXT NOT NULL REFERENCES sales(id),
  device_id  TEXT NOT NULL,
  name       TEXT NOT NULL,
  joined_at  TEXT NOT NULL,
  PRIMARY KEY (sale_id, device_id)
);

CREATE TABLE IF NOT EXISTS owners (
  id         TEXT PRIMARY KEY,
  sale_id    TEXT NOT NULL REFERENCES sales(id),
  name       TEXT NOT NULL,
  color      TEXT NOT NULL,
  created_at TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS items (
  id           TEXT PRIMARY KEY,
  sale_id      TEXT NOT NULL REFERENCES sales(id),
  number       INTEGER NOT NULL,
  title        TEXT NOT NULL,
  price_cents  INTEGER NOT NULL,
  owner_id     TEXT NOT NULL REFERENCES owners(id),
  status       TEXT NOT NULL DEFAULT 'available',
  sold_by      TEXT,
  sold_by_name TEXT,
  sold_at      TEXT,
  created_by   TEXT NOT NULL,
  created_at   TEXT NOT NULL,
  UNIQUE (sale_id, number)
);

CREATE INDEX IF NOT EXISTS idx_items_sale ON items(sale_id, status);
