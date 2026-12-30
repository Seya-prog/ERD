# Addis Eats — Reflection Answers & pgAdmin Submission Guide

## Reflection Questions

### 1. What problem does a primary key solve?
A primary key uniquely identifies every single row in a table and guarantees that the identifier is never empty (`NOT NULL`) or duplicated. Without a primary key, two records with similar data (for example, two customers with the same name) could not be reliably distinguished, updated, or referenced by foreign keys in other tables.

### 2. Why does `menu_items` need `restaurant_id`?
`restaurant_id` is the foreign key that links each menu item to the exact restaurant that sells it. In a one-to-many relationship (`restaurants` 1 → many `menu_items`), the foreign key goes on the "many" side so that one restaurant can offer many dishes while PostgreSQL rejects any menu item pointing to a non-existent restaurant.

### 3. Why do we need `order_items` instead of putting several menu item IDs in one `orders` row?
Orders and menu items have a many-to-many relationship: one order can include several dishes, and the same dish can appear in many different orders. Storing multiple item IDs inside one `orders` row would either force a fixed limit on items per order (e.g., `item1`, `item2`, `item3`) or pack comma-separated values into one column, making joins, foreign-key checks, and totals messy or impossible. The `order_items` linking table resolves this cleanly into two one-to-many relationships and also stores per-line details like `quantity` and `unit_price_santim` (preserving the price at the time of ordering even if the menu price changes later).

### 4. What is the difference between `INNER JOIN` and `LEFT JOIN`?
An `INNER JOIN` (written simply as `JOIN`) returns only the rows that have a matching key in **both** tables. A `LEFT JOIN` returns **every** row from the left table along with matching rows from the right table, filling the right table's columns with `NULL` whenever no match exists (for example, showing a restaurant that has no menu items yet, or a customer who has placed zero orders).

### 5. What does `ROLLBACK` do?
`ROLLBACK` cancels all changes made inside the current transaction since `BEGIN`, restoring the database to the exact state it was in before the transaction started. In our test, inserting a `'test_order'` inside `BEGIN` and then running `ROLLBACK` ensures the test row is never saved to the `orders` table (unlike `COMMIT`, which makes changes permanent).

### 6. Why might PostgreSQL ignore an index on a very small table?
PostgreSQL's query planner compares the estimated cost of every plan before running a query. On a tiny table that fits in a single disk page (just a few rows), reading the whole table sequentially (`Seq Scan`) requires fewer page reads and less overhead than reading the index first and then jumping to the table heap (`Index Scan` / `Bitmap Heap Scan`). As the table grows larger and the filter selects a small fraction of rows, the index becomes cheaper and the planner switches to using it.

---

## Part 7 Challenge Summary (What Was Added in `addis_eats_schema.sql`)

| Task | Added Record(s) |
| --- | --- |
| **1. Third customer & third restaurant** | Customer 3: `Dawit Bekele` (`0911000003`, `Kirkos`); Restaurant 3: `Tibs House` (`Kirkos`). Also added Customer 4 (`Selamawit Girma`, no orders) and Restaurant 4 (`Merkato Cafe`, no menu items) so `LEFT JOIN` queries visibly show `NULL` / `0`. |
| **2. Menu items for new restaurant** | `Special Tibs` (`32000` santim) and `Kitfo` (`30000` santim) for `Tibs House`. |
| **3. New order with two `order_items`** | Order 3 for `Dawit Bekele` at `Tibs House` (`delivered`) with `1 × Special Tibs` (`32000`) and `2 × Kitfo` (`30000`), paid `92000` santim via `CBE Birr` (while Order 2 remains unpaid to demonstrate `1 → 0..1`). |
| **4. Four-table JOIN with line total** | Query #2 in `addis_eats_queries.sql` computes `(oi.quantity * oi.unit_price_santim) AS line_total_santim`. |
| **5. `LEFT JOIN` restaurants & menu items** | Query #5 in `addis_eats_queries.sql` lists every restaurant, including `Merkato Cafe` with `NULL` dish columns. |
| **6. Foreign-key index + `EXPLAIN`** | `CREATE INDEX orders_customer_id_idx ON orders(customer_id);` and Query #6 (`EXPLAIN SELECT * FROM orders WHERE customer_id = 1;`). |
| **7. Transaction & `ROLLBACK`** | Query #7a (`BEGIN` + `INSERT` + `SELECT`) and Query #7b (`ROLLBACK` + `SELECT`) in `addis_eats_queries.sql`. |

---

## pgAdmin 4 Screenshots (`screenshots/`)

All verification queries were executed against `addis_eats_student` in pgAdmin 4:

1. `screenshots/01_six_tables.png` — All six tables confirmed via `information_schema.tables` (`customers`, `menu_items`, `order_items`, `orders`, `payments`, `restaurants`).
2. `screenshots/02_four_table_join.png` — Four-table `JOIN` showing order ID, customer, restaurant, dish, quantity, unit price, and `line_total_santim`.
3. `screenshots/03_left_join_customers_orders.png` — `LEFT JOIN` showing all customers, including `Selamawit Girma` with `[null]` order columns.
4. `screenshots/04_count_orders_per_customer.png` — `COUNT(o.order_id)` per customer showing `0` for `Selamawit Girma`.
5. `screenshots/05_left_join_restaurants_menu_items.png` — `LEFT JOIN` listing every restaurant and its menu items, including `Merkato Cafe` with `[null]` dish columns.
6. `screenshots/06_explain_output.png` — `EXPLAIN` output on `orders` filtered by `customer_id = 1` (`Seq Scan on orders`).
7. `screenshots/07_transaction_insert.png` — Transaction test inserting `'test_order'` into `orders`.
8. `screenshots/08_transaction_orders_check.png` — Querying `orders` during the transaction test to inspect the inserted `'test_order'` row.
