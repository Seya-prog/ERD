-- ============================================================================
-- Addis Eats — Verification, Test, and Challenge Queries (Parts 5, 6, and 7)
-- ============================================================================
-- Run each query individually in pgAdmin Query Tool (highlight a query and
-- press F5) after running addis_eats_schema.sql.
-- ============================================================================

-- ----------------------------------------------------------------------------
-- 1. Step 5: Confirm all six tables exist
--    (Also expand Schemas -> public -> Tables in pgAdmin for Screenshot #1)
-- ----------------------------------------------------------------------------
SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'public'
ORDER BY table_name;

-- ----------------------------------------------------------------------------
-- 2. Part 6 Test A & Part 7 Task 4: Four-table JOIN with line total
--    Shows order ID, customer, restaurant, dish, quantity, and line total
--    (quantity * unit_price_santim).
--    --> Use this query for Screenshot #2 (four-table JOIN result).
-- ----------------------------------------------------------------------------
SELECT
    o.order_id,
    c.full_name AS customer,
    r.name AS restaurant,
    m.item_name AS dish,
    oi.quantity,
    oi.unit_price_santim,
    (oi.quantity * oi.unit_price_santim) AS line_total_santim
FROM orders o
JOIN customers c     ON c.customer_id  = o.customer_id
JOIN restaurants r   ON r.restaurant_id = o.restaurant_id
JOIN order_items oi  ON oi.order_id    = o.order_id
JOIN menu_items m    ON m.menu_item_id = oi.menu_item_id
ORDER BY o.order_id, oi.order_item_id;

-- ----------------------------------------------------------------------------
-- 3. Part 6 Test B: Show all customers, including customers with no orders
--    (Selamawit Girma has NULL order_id and order_status.)
-- ----------------------------------------------------------------------------
SELECT
    c.full_name,
    o.order_id,
    o.order_status
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.customer_id
ORDER BY c.customer_id;

-- ----------------------------------------------------------------------------
-- 4. Part 6 Test C: Count orders for each customer
--    (Selamawit Girma shows 0 because COUNT(o.order_id) ignores NULL.)
-- ----------------------------------------------------------------------------
SELECT
    c.full_name,
    COUNT(o.order_id) AS number_of_orders
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.customer_id
GROUP BY c.customer_id, c.full_name
ORDER BY c.full_name;

-- ----------------------------------------------------------------------------
-- 5. Part 7 Task 5: LEFT JOIN listing every restaurant and its menu items,
--    including a restaurant with no menu items (Merkato Cafe shows NULL).
--    --> Use this query for Screenshot #3 (LEFT JOIN result).
-- ----------------------------------------------------------------------------
SELECT
    r.restaurant_id,
    r.name AS restaurant,
    r.area,
    m.menu_item_id,
    m.item_name AS dish,
    m.price_santim
FROM restaurants r
LEFT JOIN menu_items m ON m.restaurant_id = r.restaurant_id
ORDER BY r.restaurant_id, m.menu_item_id;

-- ----------------------------------------------------------------------------
-- 6. Part 6 Test D & Part 7 Task 6: Inspect query plan using EXPLAIN
--    (The index orders_customer_id_idx was created in addis_eats_schema.sql.)
--    --> Use this query for Screenshot #4 (EXPLAIN output).
-- ----------------------------------------------------------------------------
EXPLAIN
SELECT *
FROM orders
WHERE customer_id = 1;

-- ----------------------------------------------------------------------------
-- 7. Part 6 Test E & Part 7 Task 7: Transaction and ROLLBACK demonstration
--    Run block 7a first to see the temporary 'test_order' inside the open
--    transaction, then run block 7b to roll it back and verify it is gone.
-- ----------------------------------------------------------------------------

-- 7a. Start transaction, insert test order, and inspect:
BEGIN;

INSERT INTO orders (customer_id, restaurant_id, order_status)
VALUES (1, 1, 'test_order');

SELECT * FROM orders ORDER BY order_id;

-- 7b. Roll back the transaction and confirm 'test_order' is not left behind:
ROLLBACK;

SELECT * FROM orders ORDER BY order_id;
