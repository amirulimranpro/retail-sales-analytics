-- =============================================================================
-- 03_data_validation_checks.sql
-- Retail Sales & Profitability Analysis
-- =============================================================================

USE retail_sales_analytics;

-- 1. Row Count Reconciliation
SELECT 'dim_date'         AS table_name, COUNT(*) AS actual_rows, 1466 AS expected_rows, IF(COUNT(*) = 1466, 'PASS', 'FAIL') AS status FROM dim_date
UNION ALL
SELECT 'dim_customer',                   COUNT(*),                 793,                  IF(COUNT(*) = 793,  'PASS', 'FAIL')           FROM dim_customer
UNION ALL
SELECT 'dim_product',                    COUNT(*),                1894,                  IF(COUNT(*) = 1894, 'PASS', 'FAIL')           FROM dim_product
UNION ALL
SELECT 'dim_geography',                  COUNT(*),                 632,                  IF(COUNT(*) = 632,  'PASS', 'FAIL')           FROM dim_geography
UNION ALL
SELECT 'fact_order_lines',               COUNT(*),                9993,                  IF(COUNT(*) = 9993, 'PASS', 'FAIL')           FROM fact_order_lines;

-- 2. Verify Financial Totals & Accounting Identity (sales - profit = implied_cost)
SELECT
    ROUND(SUM(sales), 2)                                   AS total_sales_usd,
    ROUND(SUM(profit), 2)                                  AS total_profit_usd,
    ROUND(SUM(implied_cost), 2)                            AS total_implied_cost_usd,
    ROUND(SUM(sales) - SUM(profit) - SUM(implied_cost), 4) AS accounting_identity_diff,
    COUNT(DISTINCT order_id)                               AS distinct_orders,
    SUM(is_loss_making)                                    AS loss_making_lines
FROM fact_order_lines;

-- 3. Audit Surrogate Product Key Resolution (32 reused Product IDs cleanly preserved)
SELECT
    COUNT(DISTINCT product_id)  AS distinct_product_ids,
    COUNT(*)                    AS distinct_product_keys,
    COUNT(*) - COUNT(DISTINCT product_id) AS reused_id_extra_skus
FROM dim_product;

-- 4. Verify Postal Code Handling (Zero NULLs; transparent 'MISSING' for Burlington VT)
SELECT
    SUM(CASE WHEN postal_code = 'MISSING' THEN 1 ELSE 0 END) AS missing_postal_geo_rows,
    SUM(CASE WHEN postal_code <> 'MISSING' AND LENGTH(postal_code) <> 5 THEN 1 ELSE 0 END) AS non_5digit_zips
FROM dim_geography;
