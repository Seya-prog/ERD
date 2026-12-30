# Addis Eats — From ER Diagram to PostgreSQL

Database design and PostgreSQL implementation for the **Addis Eats** food delivery application exercise.

## Submission Files

| Deliverable | File |
| --- | --- |
| Editable ERD (diagrams.net / draw.io) | [`addis_eats_erd.drawio`](addis_eats_erd.drawio) |
| Exported ERD (PNG & PDF) | [`addis_eats_erd.png`](addis_eats_erd.png) · [`addis_eats_erd.pdf`](addis_eats_erd.pdf) |
| PostgreSQL Schema & Sample Data | [`addis_eats_schema.sql`](addis_eats_schema.sql) |
| Verification & Challenge Queries | [`addis_eats_queries.sql`](addis_eats_queries.sql) |
| Reflection Answers | [`reflection_answers.md`](reflection_answers.md) |
| pgAdmin 4 Screenshots | [`screenshots/`](screenshots/) |

## Entity Relationship Diagram

![Addis Eats — Database ERD](addis_eats_erd.png)

## pgAdmin 4 Screenshots

### 1. Six Tables in `addis_eats_student`
![Six tables in pgAdmin](screenshots/01_six_tables.png)

### 2. Four-Table `JOIN` with Line Total (`quantity * unit_price_santim`)
![Four-table JOIN result](screenshots/02_four_table_join.png)

### 3. `LEFT JOIN` — All Customers Including Customers With No Orders
![LEFT JOIN customers and orders](screenshots/03_left_join_customers_orders.png)

### 4. Order Count per Customer (`COUNT(o.order_id)`)
![Order count per customer](screenshots/04_count_orders_per_customer.png)

### 5. `LEFT JOIN` — All Restaurants Including a Restaurant With No Menu Items
![LEFT JOIN restaurants and menu items](screenshots/05_left_join_restaurants_menu_items.png)

### 6. `EXPLAIN` Output on Indexed Foreign-Key Column (`orders_customer_id_idx`)
![EXPLAIN output](screenshots/06_explain_output.png)

### 7. Transaction Test — Insert `'test_order'` & Inspect `orders`
![Transaction insert](screenshots/07_transaction_insert.png)
![Transaction orders check](screenshots/08_transaction_orders_check.png)

## Reflection Answers

See [`reflection_answers.md`](reflection_answers.md) for concise answers to all six reflection questions.
