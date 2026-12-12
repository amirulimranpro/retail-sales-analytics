-- =============================================================================
-- 04_exploratory_analysis.sql
-- Retail Sales & Profitability Analysis
-- =============================================================================

USE retail_sales_analytics;

-- Shipping modes and discount bands in the cleaned transaction table
SELECT DISTINCT ship_mode, discount_band
FROM fact_order_lines
ORDER BY ship_mode, discount_band;

-- Customer segment orders, revenue, profit, and profit margin
SELECT
    c.segment,
    COUNT(DISTINCT f.customer_id)                AS customers,
    COUNT(DISTINCT f.order_id)                   AS orders,
    ROUND(SUM(f.sales), 2)                       AS revenue_usd,
    ROUND(SUM(f.profit), 2)                      AS profit_usd,
    ROUND(SUM(f.profit) / SUM(f.sales) * 100, 2) AS profit_margin_pct
FROM fact_order_lines f
JOIN dim_customer c ON f.customer_id = c.customer_id
GROUP BY c.segment
ORDER BY revenue_usd DESC;

-- Shipping lead times and profitability by ship mode
SELECT
    ship_mode,
    COUNT(DISTINCT order_id)                 AS orders,
    ROUND(AVG(ship_days), 2)                 AS avg_ship_days,
    MIN(ship_days)                           AS min_ship_days,
    MAX(ship_days)                           AS max_ship_days,
    ROUND(SUM(sales), 2)                     AS revenue_usd,
    ROUND(SUM(profit) / SUM(sales) * 100, 2) AS profit_margin_pct
FROM fact_order_lines
GROUP BY ship_mode
ORDER BY avg_ship_days;

-- US states with cumulative net losses and average discount levels
SELECT
    g.region,
    g.state,
    COUNT(DISTINCT f.order_id)                   AS orders,
    ROUND(SUM(f.sales), 2)                       AS revenue_usd,
    ROUND(SUM(f.profit), 2)                      AS profit_usd,
    ROUND(SUM(f.profit) / SUM(f.sales) * 100, 2) AS profit_margin_pct,
    ROUND(AVG(f.discount) * 100, 2)              AS avg_discount_pct
FROM fact_order_lines f
JOIN dim_geography g ON f.geo_key = g.geo_key
GROUP BY g.region, g.state
HAVING SUM(f.profit) < 0
ORDER BY profit_usd ASC;

-- Calendar day order coverage in 2018
SELECT
    CASE WHEN f.row_id IS NULL THEN 'No Orders' ELSE 'Has Orders' END AS day_activity,
    COUNT(DISTINCT d.date_key) AS calendar_days_in_2018
FROM dim_date d
LEFT JOIN fact_order_lines f ON d.date_key = f.order_date
WHERE d.year = 2018
GROUP BY day_activity;
