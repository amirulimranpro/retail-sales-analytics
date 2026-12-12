-- =============================================================================
-- 02_load_data.sql
-- Retail Sales & Profitability Analysis
-- Run from repository root:
--   cd retail-sales-analytics
--   mysql --local-infile=1 -u root -p < sql/02_load_data.sql
-- =============================================================================

USE retail_sales_analytics;

LOAD DATA LOCAL INFILE 'data/processed/dim_date.csv'
INTO TABLE dim_date
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(date_key, year, quarter, year_quarter, month_num, month_name, month_short, `year_month`, @dow)
SET day_of_week = TRIM(TRAILING '\r' FROM @dow);

LOAD DATA LOCAL INFILE 'data/processed/dim_customer.csv'
INTO TABLE dim_customer
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(customer_id, customer_name, @seg)
SET segment = TRIM(TRAILING '\r' FROM @seg);

LOAD DATA LOCAL INFILE 'data/processed/dim_product.csv'
INTO TABLE dim_product
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(product_key, product_id, category, sub_category, product_name);

LOAD DATA LOCAL INFILE 'data/processed/dim_geography.csv'
INTO TABLE dim_geography
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(geo_key, country, region, state, city, @pc)
SET postal_code = TRIM(TRAILING '\r' FROM @pc);

LOAD DATA LOCAL INFILE 'data/processed/fact_order_lines.csv'
INTO TABLE fact_order_lines
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(row_id, order_id, order_date, ship_date, ship_days, ship_mode, customer_id, geo_key, product_key, sales, quantity, discount, discount_band, profit, implied_cost, profit_margin_pct, @loss_flag)
SET is_loss_making = TRIM(TRAILING '\r' FROM @loss_flag);
