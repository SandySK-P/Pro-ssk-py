-- =====================================================
-- Procurement Practice Database (for learning SQL)
-- Paste this whole file into https://sqliteonline.com
-- (or DB Browser for SQLite) and click Run.
-- =====================================================

DROP TABLE IF EXISTS invoices;
DROP TABLE IF EXISTS bids;
DROP TABLE IF EXISTS auctions;
DROP TABLE IF EXISTS po_lines;
DROP TABLE IF EXISTS purchase_orders;
DROP TABLE IF EXISTS materials;
DROP TABLE IF EXISTS suppliers;

-- Who we buy from
CREATE TABLE suppliers (
  supplier_id   INTEGER PRIMARY KEY,
  supplier_name TEXT NOT NULL,
  country       TEXT,
  category      TEXT,      -- what they supply
  rating        REAL       -- 1 to 5
);

-- What we buy (the material master; mmid = Material Master ID)
CREATE TABLE materials (
  mmid          TEXT PRIMARY KEY,
  description   TEXT,
  category      TEXT,
  uom           TEXT       -- unit of measure
);

-- Purchase order header
CREATE TABLE purchase_orders (
  po_number     TEXT PRIMARY KEY,
  supplier_id   INTEGER REFERENCES suppliers(supplier_id),
  plant         TEXT,
  po_date       TEXT,      -- YYYY-MM-DD
  status        TEXT       -- Open / Received / Closed / Cancelled
);

-- Purchase order lines (one PO can have many items)
CREATE TABLE po_lines (
  line_id       INTEGER PRIMARY KEY,
  po_number     TEXT REFERENCES purchase_orders(po_number),
  mmid          TEXT REFERENCES materials(mmid),
  quantity      INTEGER,
  unit_price    REAL
);

-- Sourcing auctions
CREATE TABLE auctions (
  auction_id    INTEGER PRIMARY KEY,
  title         TEXT,
  mmid          TEXT REFERENCES materials(mmid),
  start_date    TEXT,
  baseline_price REAL,     -- price before the auction
  status        TEXT       -- Draft / Live / Closed / Awarded
);

-- Bids placed by suppliers in auctions
CREATE TABLE bids (
  bid_id        INTEGER PRIMARY KEY,
  auction_id    INTEGER REFERENCES auctions(auction_id),
  supplier_id   INTEGER REFERENCES suppliers(supplier_id),
  bid_price     REAL,
  bid_time      TEXT
);

-- Supplier invoices
CREATE TABLE invoices (
  invoice_id    TEXT PRIMARY KEY,
  po_number     TEXT REFERENCES purchase_orders(po_number),
  invoice_date  TEXT,
  amount        REAL,
  status        TEXT       -- Pending / Approved / Paid / On Hold
);

-- ---------- Sample data ----------
INSERT INTO suppliers VALUES
 (1, 'PackRight India',     'India',  'Packaging',   4.5),
 (2, 'BoxCo Global',        'China',  'Packaging',   3.8),
 (3, 'SweetSource Ltd',     'Brazil', 'Ingredients', 4.2),
 (4, 'DairyPure',           'India',  'Ingredients', 4.7),
 (5, 'FilmTech Polymers',   'Spain',  'Packaging',   3.5),
 (6, 'MRO Supplies Hub',    'Mexico', 'MRO',         4.0),
 (7, 'Canada Cartons',      'Canada', 'Packaging',   NULL);

INSERT INTO materials VALUES
 ('100045678', 'Corrugated box 40x30cm brown', 'Packaging',   'EA'),
 ('100045679', 'Corrugated Box 40X30 Brown',   'Packaging',   'EA'),   -- duplicate! same item, different MMID
 ('100050001', 'Sugar refined',                'Ingredients', 'KG'),
 ('100050002', 'Skimmed milk powder',          'Ingredients', 'KG'),
 ('100060010', 'Shrink film 25 micron',        'Packaging',   'KG'),
 ('100070100', 'Conveyor belt spare',          'MRO',         'EA'),
 ('100070101', 'Safety gloves',                'MRO',         NULL);   -- missing unit of measure!

INSERT INTO purchase_orders VALUES
 ('PO-1001', 1, 'Pune',      '2026-09-05', 'Closed'),
 ('PO-1002', 2, 'Shanghai',  '2026-09-12', 'Received'),
 ('PO-1003', 3, 'Sao Paulo', '2026-10-01', 'Open'),
 ('PO-1004', 4, 'Pune',      '2026-10-03', 'Received'),
 ('PO-1005', 5, 'Madrid',    '2026-10-15', 'Open'),
 ('PO-1006', 1, 'Pune',      '2026-10-20', 'Open'),
 ('PO-1007', 6, 'Monterrey', '2026-11-02', 'Cancelled'),
 ('PO-1008', 4, 'Mumbai',    '2026-11-10', 'Open');

INSERT INTO po_lines VALUES
 (1,  'PO-1001', '100045678', 5000, 12.00),
 (2,  'PO-1002', '100045679', 8000, 10.50),
 (3,  'PO-1003', '100050001', 20000, 0.55),
 (4,  'PO-1004', '100050002', 3000, 3.20),
 (5,  'PO-1005', '100060010', 1500, 2.80),
 (6,  'PO-1006', '100045678', 6000, 11.80),
 (7,  'PO-1006', '100060010', 500, 2.95),
 (8,  'PO-1007', '100070100', 10, 450.00),
 (9,  'PO-1008', '100050002', 2500, 3.35),
 (10, 'PO-1008', '100050001', 10000, 0.58);

INSERT INTO auctions VALUES
 (501, 'Corrugated boxes FY27',  '100045678', '2026-10-10', 12.00, 'Awarded'),
 (502, 'Shrink film Q1',         '100060010', '2026-11-05', 2.90,  'Closed'),
 (503, 'Refined sugar LATAM',    '100050001', '2026-11-20', 0.60,  'Live'),
 (504, 'Milk powder India',      '100050002', '2026-12-01', 3.30,  'Draft');

INSERT INTO bids VALUES
 (1,  501, 1, 11.90, '2026-10-10 10:01'),
 (2,  501, 2, 11.50, '2026-10-10 10:04'),
 (3,  501, 7, 11.40, '2026-10-10 10:07'),
 (4,  501, 1, 11.20, '2026-10-10 10:12'),
 (5,  501, 2, 11.10, '2026-10-10 10:15'),
 (6,  502, 5, 2.85,  '2026-11-05 15:00'),
 (7,  502, 1, 2.70,  '2026-11-05 15:03'),
 (8,  502, 5, 2.65,  '2026-11-05 15:09'),
 (9,  503, 3, 0.58,  '2026-11-20 09:30'),
 (10, 503, 3, 0.57,  '2026-11-20 09:45');

INSERT INTO invoices VALUES
 ('INV-9001', 'PO-1001', '2026-09-20', 60000.00, 'Paid'),
 ('INV-9002', 'PO-1002', '2026-09-30', 84000.00, 'Approved'),
 ('INV-9003', 'PO-1004', '2026-10-18', 9900.00,  'On Hold'),    -- PO value is 9,600: mismatch!
 ('INV-9004', 'PO-1003', '2026-10-25', 11000.00, 'Pending'),
 ('INV-9005', 'PO-1006', '2026-11-05', 72275.00, 'Pending');

-- Quick check: run this after loading
SELECT * FROM suppliers;
