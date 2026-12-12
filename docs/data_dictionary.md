# Data Dictionary — Retail Sales & Profitability Analysis

Conformed relational Star Schema exported to `data/processed/` and loaded identically into Excel, MySQL 8.4, and Power BI Desktop.

---

## 1. Dimension Tables

### `dim_date.csv` (`1,466` rows — Daily calendar `2015-01-01` to `2019-01-05`)
| Column | Type | Description |
|---|---|---|
| `date_key` | DATE (PK) | Calendar date (`YYYY-MM-DD`) |
| `year` | SMALLINT | Calendar year (`2015`–`2019`) |
| `quarter` | TINYINT | Quarter (`1`–`4`) |
| `year_quarter` | CHAR(7) | Formatted `YYYY-Q#` |
| `month_num` | TINYINT | Month number (`1`–`12`) |
| `month_name` / `month_short` | VARCHAR | Full (`January`) & abbreviated (`Jan`) month names |
| `year_month` | CHAR(7) | Sortable `YYYY-MM` |
| `day_of_week` | VARCHAR(12) | Weekday name (`Monday`–`Sunday`) |

### `dim_customer.csv` (`793` rows)
| Column | Type | Description |
|---|---|---|
| `customer_id` | VARCHAR(15) (PK) | Unique customer code (e.g. `TC-20980`) |
| `customer_name` | VARCHAR(80) | Customer full name |
| `segment` | VARCHAR(25) | `Consumer`, `Corporate`, or `Home Office` |

### `dim_product.csv` (`1,894` rows)
| Column | Type | Description |
|---|---|---|
| `product_key` | INT (PK) | Surrogate primary key resolving `32` reused `product_id` values |
| `product_id` | VARCHAR(25) | Source SKU code (e.g. `FUR-BO-10001798`) |
| `category` | VARCHAR(30) | `Furniture`, `Office Supplies`, or `Technology` |
| `sub_category` | VARCHAR(40) | 17 product sub-categories (`Copiers`, `Phones`, `Tables`, etc.) |
| `product_name` | VARCHAR(200) | Full product description |

### `dim_geography.csv` (`632` rows)
| Column | Type | Description |
|---|---|---|
| `geo_key` | INT (PK) | Surrogate primary key on `(country, region, state, city, postal_code)` |
| `country` | VARCHAR(30) | `United States` |
| `region` | VARCHAR(20) | `West`, `East`, `Central`, `South` |
| `state` | VARCHAR(40) | US State (49 states represented) |
| `city` | VARCHAR(60) | City name (`531` cities) |
| `postal_code` | VARCHAR(10) | Zero-padded 5-digit US ZIP code, or `'MISSING'` for 11 Burlington VT rows |

---

## 2. Fact Table

### `fact_order_lines.csv` (`9,993` rows — Grain: 1 row per unique order line item)
| Column | Type | Unit / Rule | Description |
|---|---|---|---|
| `row_id` | INT (PK) | Surrogate line ID | Original unique line identifier (`Row ID 3407` duplicate excluded) |
| `order_id` | VARCHAR(25) | Order code | Multi-line order identifier (`5,009` distinct orders — use `DISTINCTCOUNT` for order count!) |
| `order_date` | DATE (FK→`dim_date`) | `YYYY-MM-DD` | Primary active date relationship |
| `ship_date` | DATE (FK→`dim_date`) | `YYYY-MM-DD` | Secondary (inactive in Power BI) shipment date |
| `ship_days` | TINYINT | Days | `ship_date - order_date` (`0`–`7` days) |
| `ship_mode` | VARCHAR(25) | Category | `Standard Class`, `Second Class`, `First Class`, `Same Day` |
| `customer_id` | VARCHAR(15) (FK) | Customer key | Links to `dim_customer` |
| `geo_key` | INT (FK) | Geo key | Links to `dim_geography` |
| `product_key` | INT (FK) | Product key | Links to `dim_product` |
| `sales` | DECIMAL(12,4) | USD (`$`) | Net line revenue after discount |
| `quantity` | INT | Units | Units sold on line item |
| `discount` | DECIMAL(5,4) | Ratio (`0.00`–`0.80`) | Line discount rate |
| `discount_band` | VARCHAR(25) | Bucket | `0% (No Discount)`, `1% - 20%`, `21% - 40%`, `> 40% (Deep Discount)` |
| `profit` | DECIMAL(12,4) | USD (`$`) | Net line profit or loss |
| `implied_cost` | DECIMAL(12,4) | USD (`$`) | Accounting identity `sales - profit` |
| `profit_margin_pct` | DECIMAL(8,2) | `%` | Line-level `profit / sales * 100` (never averaged in BI; use `SUM(profit)/SUM(sales)`) |
| `is_loss_making` | TINYINT(1) | Flag (`0`/`1`) | `1` if `profit < 0`, else `0` |
