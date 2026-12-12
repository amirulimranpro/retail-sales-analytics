# Business Requirements Document — Retail Sales & Profitability Analysis

**Project:** `retail-sales-analytics` (Portfolio Project 02)  
**Version:** 1.0  
**Date:** 2026-12-12  

---

## 1. Project Background
A multi-regional US retail distributor operating across three core product categories (**Technology**, **Office Supplies**, **Furniture**) and three customer segments (**Consumer**, **Corporate**, **Home Office**) experienced solid top-line revenue growth (`$484k` in 2015 to `$733k` in 2018), yet profit margins have stagnated near `12.5%` with nearly 1 in 5 order lines (`18.7%`) generating net losses.

## 2. Business Problem
Commercial leadership lacks an integrated relational analytics layer to diagnose *where* margin leakage occurs—specifically separating top-line revenue volume from true net profitability across products, regions, discount bands, and individual high-value accounts.

## 3. Stakeholders
- **Commercial / Sales Director:** Evaluates regional performance (West, East, South, Central) and sets sales discount governance policies.
- **Category & Merchandising Manager:** Identifies high-margin hero sub-categories vs. chronically loss-making product lines (e.g., Tables, Bookcases, Supplies).
- **Finance & FP&A Analyst:** Monitors monthly/annual revenue and profit trends, profit margin %, and customer profitability concentration.

## 4. Analytical Objectives
1. Establish an audited Star Schema (`dim_date`, `dim_customer`, `dim_product`, `dim_geography`, `fact_order_lines`) resolving source duplicate keys and multi-name `Product ID` collisions.
2. Quantify total revenue, profit, profit margin %, order volume, and Average Order Value (AOV) across time (`2015–2018`).
3. Diagnose product category/sub-category profit drivers and regional margin underperformance.
4. Measure the exact relationship between discount bands (`0%`, `1–20%`, `21–40%`, `>40%`) and line-level loss rates.
5. Contrast top customers by Revenue vs. top customers by Profit to surface value-destroying accounts.

## 5. Business Questions
1. What are the total revenue and profit?
2. Which products and categories perform best?
3. Which regions are underperforming?
4. What are the monthly and annual sales trends?
5. How are discounts associated with profitability?
6. Which customers generate the most value?

## 6. KPI Definitions & Calculation Rules

| KPI | Formula | Format | Guardrail |
|---|---|---|---|
| **Total Revenue** | `SUM(fact_order_lines[sales])` | `$#,##0.00` / `$#,##0` | Excludes exact duplicate `Row ID 3407` (`$2,296,919.49`) |
| **Total Profit** | `SUM(fact_order_lines[profit])` | `$#,##0.00` / `$#,##0` | Net of positive & negative profit lines (`$286,409.08`) |
| **Profit Margin (%)** | `SUM(profit) / SUM(sales)` | `0.00%` | **Ratio of sums** (`12.47%`) — NEVER average row-level `profit_margin_pct`! |
| **Total Orders** | `DISTINCTCOUNT(fact_order_lines[order_id])` | `#,##0` | `5,009` unique orders (never `COUNT(row_id)`, which counts `9,993` order lines!) |
| **Average Order Value (AOV)** | `Total Revenue / Total Orders` | `$#,##0.00` | `$458.56` (distinct order denominator) |
| **Total Quantity** | `SUM(fact_order_lines[quantity])` | `#,##0` | `37,871` units sold |
| **Loss-Making Line Rate (%)** | `COUNT(lines WHERE profit < 0) / COUNT(lines)` | `0.0%` | `18.71%` (`1,870 / 9,993`) |
| **Average Shipping Lead Time** | `AVERAGE(fact_order_lines[ship_days])` | `0.0 "days"` | Verified `0` rows where `ship_date < order_date` |

## 7. Scope, Assumptions & Limitations
- **In Scope:** 4 years (`2015–2018`) of clean transactional order lines (`9,993` rows); Python ETL; Excel QA workbook; MySQL 8.4 Star Schema & advanced SQL (`JOIN`, `CTE`, `LAG`, `RANK`, `DENSE_RANK`, running totals); 3-page Power BI Desktop (`PBIP`/`TMDL`/`PBIR`) report.
- **Assumptions:** `Sales` is net of line discount; `implied_cost = Sales - Profit` represents total line COGS + direct order fulfillment cost embedded in Tableau's Superstore profit calculation.
- **Limitations:** Benchmark USD retail dataset; no product returns table, no customer acquisition/marketing cost, and no unit list price before discount.
