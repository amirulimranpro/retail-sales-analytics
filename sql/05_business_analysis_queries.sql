-- =============================================================================
-- 05_business_analysis_queries.sql
-- Retail Sales & Profitability Analysis
-- Purpose: Business analysis queries covering margin, products, regions, and discounts.
-- =============================================================================

USE retail_sales_analytics;

-- -----------------------------------------------------------------------------
-- BQ1: What are the total revenue and profit? (Executive Headline Summary)
-- -----------------------------------------------------------------------------
SELECT
    COUNT(DISTINCT order_id)                                        AS total_orders,
    COUNT(*)                                                        AS total_order_lines,
    SUM(quantity)                                                   AS total_units_sold,
    ROUND(SUM(sales), 2)                                            AS total_revenue_usd,
    ROUND(SUM(profit), 2)                                           AS total_profit_usd,
    ROUND(SUM(profit) / SUM(sales) * 100, 2)                        AS profit_margin_pct,
    ROUND(SUM(sales) / COUNT(DISTINCT order_id), 2)                 AS avg_order_value_usd,
    SUM(is_loss_making)                                             AS loss_making_lines,
    ROUND(SUM(is_loss_making) / COUNT(*) * 100, 2)                  AS loss_line_rate_pct
FROM fact_order_lines;

-- -----------------------------------------------------------------------------
-- BQ2A: Category Performance with Share of Total Revenue & Profit
-- -----------------------------------------------------------------------------
WITH cat_agg AS (
    SELECT
        p.category,
        COUNT(DISTINCT f.order_id) AS orders,
        SUM(f.quantity)            AS units_sold,
        SUM(f.sales)               AS revenue,
        SUM(f.profit)              AS profit,
        AVG(f.discount)            AS avg_discount
    FROM fact_order_lines f
    JOIN dim_product p ON f.product_key = p.product_key
    GROUP BY p.category
)
SELECT
    category,
    orders,
    units_sold,
    ROUND(revenue, 2)                                              AS revenue_usd,
    ROUND(revenue / SUM(revenue) OVER () * 100, 2)                 AS revenue_share_pct,
    ROUND(profit, 2)                                               AS profit_usd,
    ROUND(profit / SUM(profit) OVER () * 100, 2)                   AS profit_share_pct,
    ROUND(profit / revenue * 100, 2)                               AS profit_margin_pct,
    ROUND(avg_discount * 100, 2)                                   AS avg_discount_pct
FROM cat_agg
ORDER BY profit DESC;

-- -----------------------------------------------------------------------------
-- BQ2B: Sub-Category Ranking (RANK & DENSE_RANK) Highlighting Loss Drivers
-- -----------------------------------------------------------------------------
WITH sub_agg AS (
    SELECT
        p.category,
        p.sub_category,
        SUM(f.sales)    AS revenue,
        SUM(f.profit)   AS profit,
        AVG(f.discount) AS avg_discount,
        SUM(f.is_loss_making) AS loss_lines,
        COUNT(*)        AS total_lines
    FROM fact_order_lines f
    JOIN dim_product p ON f.product_key = p.product_key
    GROUP BY p.category, p.sub_category
)
SELECT
    ROW_NUMBER() OVER (ORDER BY profit DESC)                       AS row_num,
    RANK()       OVER (ORDER BY profit DESC)                       AS profit_rank,
    DENSE_RANK() OVER (ORDER BY revenue DESC)                      AS revenue_dense_rank,
    category,
    sub_category,
    ROUND(revenue, 2)                                              AS revenue_usd,
    ROUND(profit, 2)                                               AS profit_usd,
    ROUND(profit / revenue * 100, 2)                               AS profit_margin_pct,
    ROUND(avg_discount * 100, 2)                                   AS avg_discount_pct,
    ROUND(loss_lines / total_lines * 100, 2)                       AS loss_line_pct,
    CASE
        WHEN profit < 0                 THEN 'Net Loss Driver'
        WHEN profit / revenue >= 0.20   THEN 'High-Margin Star (>=20%)'
        WHEN profit / revenue >= 0.10   THEN 'Healthy Core (10-20%)'
        ELSE 'Low-Margin Watch (<10%)'
    END AS profitability_tier
FROM sub_agg
ORDER BY profit_rank;

-- -----------------------------------------------------------------------------
-- BQ3: Which regions are underperforming? (Profit, Margin & State-Level Discount Breakdown)
-- -----------------------------------------------------------------------------
WITH reg_agg AS (
    SELECT
        g.region,
        COUNT(DISTINCT f.order_id) AS orders,
        SUM(f.sales)               AS revenue,
        SUM(f.profit)              AS profit,
        AVG(f.discount)            AS avg_discount,
        SUM(f.is_loss_making)      AS loss_lines,
        COUNT(*)                   AS total_lines
    FROM fact_order_lines f
    JOIN dim_geography g ON f.geo_key = g.geo_key
    GROUP BY g.region
)
SELECT
    RANK() OVER (ORDER BY profit / revenue DESC)                   AS margin_rank,
    region,
    orders,
    ROUND(revenue, 2)                                              AS revenue_usd,
    ROUND(profit, 2)                                               AS profit_usd,
    ROUND(profit / revenue * 100, 2)                               AS profit_margin_pct,
    ROUND(avg_discount * 100, 2)                                   AS avg_discount_pct,
    ROUND(loss_lines / total_lines * 100, 2)                       AS loss_line_pct,
    CASE
        WHEN profit / revenue < (SELECT SUM(profit) / SUM(sales) FROM fact_order_lines)
        THEN 'Below Company Margin (12.47%)'
        ELSE 'Above Company Margin'
    END AS benchmark_status
FROM reg_agg
ORDER BY margin_rank;

-- -----------------------------------------------------------------------------
-- BQ4A: Annual Sales & Profit Trend with YoY Growth (LAG)
-- -----------------------------------------------------------------------------
WITH annual AS (
    SELECT
        d.year,
        COUNT(DISTINCT f.order_id) AS orders,
        SUM(f.sales)               AS revenue,
        SUM(f.profit)              AS profit
    FROM fact_order_lines f
    JOIN dim_date d ON f.order_date = d.date_key
    GROUP BY d.year
)
SELECT
    year,
    orders,
    ROUND(revenue, 2)                                              AS revenue_usd,
    ROUND((revenue - LAG(revenue) OVER (ORDER BY year))
          / LAG(revenue) OVER (ORDER BY year) * 100, 2)            AS revenue_yoy_pct,
    ROUND(profit, 2)                                               AS profit_usd,
    ROUND((profit - LAG(profit) OVER (ORDER BY year))
          / LAG(profit) OVER (ORDER BY year) * 100, 2)             AS profit_yoy_pct,
    ROUND(profit / revenue * 100, 2)                               AS profit_margin_pct
FROM annual
ORDER BY year;

-- -----------------------------------------------------------------------------
-- BQ4B: Monthly Revenue Trend with YTD Cumulative Running Total & YoY LAG(12)
-- -----------------------------------------------------------------------------
WITH monthly AS (
    SELECT
        d.year,
        d.month_num,
        d.`year_month`,
        SUM(f.sales)  AS revenue,
        SUM(f.profit) AS profit
    FROM fact_order_lines f
    JOIN dim_date d ON f.order_date = d.date_key
    GROUP BY d.year, d.month_num, d.`year_month`
)
SELECT
    `year_month`,
    ROUND(revenue, 2)                                              AS monthly_revenue_usd,
    ROUND(SUM(revenue) OVER (PARTITION BY year ORDER BY month_num), 2) AS ytd_revenue_usd,
    ROUND((revenue - LAG(revenue, 12) OVER (ORDER BY year, month_num))
          / LAG(revenue, 12) OVER (ORDER BY year, month_num) * 100, 2) AS revenue_yoy_pct,
    ROUND(profit, 2)                                               AS monthly_profit_usd,
    ROUND(profit / revenue * 100, 2)                               AS monthly_margin_pct
FROM monthly
ORDER BY year DESC, month_num DESC
LIMIT 24;

-- -----------------------------------------------------------------------------
-- BQ5: How are discounts associated with profitability?
-- -----------------------------------------------------------------------------
SELECT
    discount_band,
    COUNT(*)                                                       AS order_lines,
    ROUND(SUM(sales), 2)                                           AS revenue_usd,
    ROUND(SUM(profit), 2)                                          AS profit_usd,
    ROUND(SUM(profit) / SUM(sales) * 100, 2)                       AS profit_margin_pct,
    SUM(is_loss_making)                                            AS loss_lines,
    ROUND(SUM(is_loss_making) / COUNT(*) * 100, 2)                 AS loss_rate_pct
FROM fact_order_lines
GROUP BY discount_band
ORDER BY CASE discount_band
    WHEN '0% (No Discount)'      THEN 1
    WHEN '1% - 20%'              THEN 2
    WHEN '21% - 40%'             THEN 3
    WHEN '> 40% (Deep Discount)' THEN 4
END;

-- -----------------------------------------------------------------------------
-- BQ6: Which customers generate the most value? (Revenue vs Profit Comparison)
-- -----------------------------------------------------------------------------
WITH cust_agg AS (
    SELECT
        c.customer_id,
        c.customer_name,
        c.segment,
        COUNT(DISTINCT f.order_id) AS orders,
        SUM(f.sales)               AS revenue,
        SUM(f.profit)              AS profit,
        AVG(f.discount)            AS avg_discount
    FROM fact_order_lines f
    JOIN dim_customer c ON f.customer_id = c.customer_id
    GROUP BY c.customer_id, c.customer_name, c.segment
),
ranked AS (
    SELECT
        *,
        RANK() OVER (ORDER BY revenue DESC) AS revenue_rank,
        RANK() OVER (ORDER BY profit DESC)  AS profit_rank,
        RANK() OVER (ORDER BY profit ASC)   AS loss_rank
    FROM cust_agg
)
SELECT
    revenue_rank,
    profit_rank,
    customer_id,
    customer_name,
    segment,
    orders,
    ROUND(revenue, 2)                                              AS revenue_usd,
    ROUND(profit, 2)                                               AS profit_usd,
    ROUND(profit / revenue * 100, 2)                               AS profit_margin_pct,
    ROUND(avg_discount * 100, 2)                                   AS avg_discount_pct
FROM ranked
WHERE revenue_rank <= 5 OR profit_rank <= 5 OR loss_rank <= 3
ORDER BY profit DESC;
