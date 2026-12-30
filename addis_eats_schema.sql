-- ============================================================================
-- Addis Eats — PostgreSQL Database Schema & Sample Data
-- Database name: addis_eats_student
-- ============================================================================
-- Run this script in pgAdmin Query Tool connected to `addis_eats_student`.
-- It creates all six tables in dependency order, inserts the starter sample
-- records plus the Part 7 challenge records, and creates a foreign-key index.
-- ============================================================================

-- ----------------------------------------------------------------------------
-- Step 1: Create parent tables (customers, restaurants)
-- ----------------------------------------------------------------------------

CREATE TABLE customers (
    customer_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_name   TEXT NOT NULL,
    phone       TEXT UNIQUE NOT NULL,
    area        TEXT NOT NULL
);

CREATE TABLE restaurants (
    restaurant_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name          TEXT NOT NULL,
    area          TEXT NOT NULL
);

-- ----------------------------------------------------------------------------
-- Step 2: Create child tables (menu_items, orders)
-- ----------------------------------------------------------------------------

CREATE TABLE menu_items (
    menu_item_id  BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    restaurant_id BIGINT NOT NULL REFERENCES restaurants(restaurant_id),
    item_name     TEXT NOT NULL,
    price_santim  INTEGER NOT NULL CHECK (price_santim > 0),
    is_available  BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE orders (
    order_id      BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    customer_id   BIGINT NOT NULL REFERENCES customers(customer_id),
    restaurant_id BIGINT NOT NULL REFERENCES restaurants(restaurant_id),
    order_status  TEXT NOT NULL DEFAULT 'placed',
    placed_at     TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- ----------------------------------------------------------------------------
-- Step 3: Create linking and payment tables (order_items, payments)
-- ----------------------------------------------------------------------------

CREATE TABLE order_items (
    order_item_id     BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    order_id          BIGINT NOT NULL REFERENCES orders(order_id),
    menu_item_id      BIGINT NOT NULL REFERENCES menu_items(menu_item_id),
    quantity          INTEGER NOT NULL CHECK (quantity > 0),
    unit_price_santim INTEGER NOT NULL CHECK (unit_price_santim > 0)
);

CREATE TABLE payments (
    payment_id     BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    order_id       BIGINT NOT NULL UNIQUE REFERENCES orders(order_id),
    amount_santim  INTEGER NOT NULL CHECK (amount_santim > 0),
    payment_method TEXT NOT NULL,
    payment_status TEXT NOT NULL DEFAULT 'pending'
);

-- ----------------------------------------------------------------------------
-- Step 4: Insert sample records (starter data + Part 7 challenge records)
-- Parent records are inserted before child records that reference them.
-- ----------------------------------------------------------------------------

-- Customers:
--   1 & 2: starter customers
--   3: Part 7 challenge third customer
--   4: extra customer with no orders (demonstrates NULL / 0 in LEFT JOIN tests)
INSERT INTO customers (full_name, phone, area) VALUES
    ('Abebe Kebede',    '0911000001', 'Bole'),
    ('Hana Tadesse',    '0911000002', 'Yeka'),
    ('Dawit Bekele',    '0911000003', 'Kirkos'),
    ('Selamawit Girma', '0911000004', 'Arada');

-- Restaurants:
--   1 & 2: starter restaurants
--   3: Part 7 challenge third restaurant
--   4: extra restaurant with no menu items (demonstrates NULL in Part 7 LEFT JOIN)
INSERT INTO restaurants (name, area) VALUES
    ('Habesha Kitchen', 'Bole'),
    ('Pasta Corner',    'Yeka'),
    ('Tibs House',      'Kirkos'),
    ('Merkato Cafe',    'Addis Ketema');

-- Menu items (prices stored in santim as whole numbers):
--   1 & 2: Habesha Kitchen (restaurant_id = 1)
--   3:     Pasta Corner    (restaurant_id = 2)
--   4 & 5: Tibs House      (restaurant_id = 3) — Part 7 challenge items
INSERT INTO menu_items (restaurant_id, item_name, price_santim) VALUES
    (1, 'Doro Wat',     25000),
    (1, 'Shiro',        12000),
    (2, 'Pasta',        18000),
    (3, 'Special Tibs', 32000),
    (3, 'Kitfo',        30000);

-- Orders:
--   1 & 2: starter orders
--   3: Part 7 challenge order for Dawit Bekele (customer_id = 3) at Tibs House (restaurant_id = 3)
INSERT INTO orders (customer_id, restaurant_id, order_status) VALUES
    (1, 1, 'placed'),
    (2, 2, 'preparing'),
    (3, 3, 'delivered');

-- Order items:
--   Order 1: 1 x Doro Wat (25000) + 2 x Shiro (12000) = 49000 santim
--   Order 2: 1 x Pasta (18000)                        = 18000 santim
--   Order 3: 1 x Special Tibs (32000) + 2 x Kitfo (30000) = 92000 santim (Part 7 challenge: 2 items)
INSERT INTO order_items (order_id, menu_item_id, quantity, unit_price_santim) VALUES
    (1, 1, 1, 25000),
    (1, 2, 2, 12000),
    (2, 3, 1, 18000),
    (3, 4, 1, 32000),
    (3, 5, 2, 30000);

-- Payments:
--   Order 1: paid via TeleBirr (49000 santim)
--   Order 2: unpaid (demonstrates 1 -> 0..1 relationship)
--   Order 3: paid via CBE Birr (92000 santim)
INSERT INTO payments (order_id, amount_santim, payment_method, payment_status) VALUES
    (1, 49000, 'TeleBirr', 'paid'),
    (3, 92000, 'CBE Birr', 'paid');

-- ----------------------------------------------------------------------------
-- Step 5: Create index on a foreign-key column (Part 6 Test D & Part 7 Task 6)
-- ----------------------------------------------------------------------------

CREATE INDEX orders_customer_id_idx
    ON orders(customer_id);
