# Retail Sales & Profitability Analysis

## 1. Project Overview
This project analyses four years of transactional retail orders (`2015–2018`, `9,993` cleaned order lines across `5,009` distinct orders) to understand revenue growth, product category margins, regional profit disparities, discount associations, and customer-level profitability.

### Executive Sales Overview Dashboard
![Executive Sales Overview](screenshots/powerbi/page1_executive_sales.jpg)

*(Additional pages: [Product & Regional Performance](screenshots/powerbi/page2_product_regional.jpg) • [Customer & Profitability Analysis](screenshots/powerbi/page3_customer_profitability.jpg))*

---

## 2. Dataset
- **Source:** Public educational Sample Superstore transactional retail CSV (`data/raw/superstore_orders.csv`, `9,994` raw rows × `21` columns; `9,993` cleaned rows, USD `$`; SHA-256 recorded in [`data/raw/download_manifest.json`](data/raw/download_manifest.json)).
- **Scope:** Order Dates `2015-01-03` to `2018-12-30`; Ship Dates `2015-01-07` to `2019-01-05`; `793` customers; `1,894` unique SKUs across `3` categories and `4` US regions (`49` states).
- Documentation: [`data/DATA_SOURCES.md`](data/DATA_SOURCES.md) and [`docs/data_dictionary.md`](docs/data_dictionary.md).

---

## 3. Tools Used
- **MySQL 8:** Normalized 5-table Star Schema (`product_key` and `geo_key` surrogate keys), portable CSV loading (`sql/02_load_data.sql`), accounting validation, joins, CTEs, and window functions (`LAG`, `RANK`, `DENSE_RANK`, YTD running totals).
- **Microsoft Excel:** 9-sheet cleaning and QA workbook ([`excel/retail_sales_cleaning_and_qa.xlsx`](excel/retail_sales_cleaning_and_qa.xlsx)) with `SUMIFS`, `COUNTIF`, `AVERAGEIFS`, `VLOOKUP`, and `IFERROR` checks.
- **Power BI Desktop:** Star Schema model (`PBIP`/`TMDL`) with active `order_date` and inactive `ship_date` relationships, `DataFolderPath` parameter, 15 DAX measures ([`docs/dax_measures.md`](docs/dax_measures.md)), and 3-page report (`PBIR`).
- **Python (Pandas — supporting):** Data download, profiling, duplicate removal, surrogate-key normalization, and CSV export.

---

## 4. Analysis and Dashboard
1. **Excel & Data Cleaning:** Audited five raw data issues without fabricating financial figures—stripped UTF-8 BOM formatting, removed 1 exact business-duplicate line (`Row ID 3407`), created surrogate keys for `32` reused `Product ID`s, zero-padded `438` 4-digit US East Coast ZIP codes, and labelled `11` missing Burlington VT ZIPs as `'MISSING'` in [`excel/retail_sales_cleaning_and_qa.xlsx`](excel/retail_sales_cleaning_and_qa.xlsx) ([`docs/cleaning_log.md`](docs/cleaning_log.md) • [formula validation checks](screenshots/excel/01_data_quality_checks.jpg)).

![Excel PivotTable — Sales, Profit and Loss-Making Lines by Discount Band](screenshots/excel/02_pivottable_discount_bands.jpg)
2. **Power BI Modelling & Report Pages:** Separated order-line vs. order-header granularity via `DISTINCTCOUNT(order_id)` (`5,009` orders vs. `9,993` lines) and computed weighted margin via `DIVIDE([Total Profit], [Total Revenue])` ([`powerbi/POWER_BI_GUIDE.md`](powerbi/POWER_BI_GUIDE.md)). Completed pages in `screenshots/powerbi/`:
   - [Page 1 — Executive Sales Overview](screenshots/powerbi/page1_executive_sales.jpg)
   - [Page 2 — Product & Regional Performance](screenshots/powerbi/page2_product_regional.jpg)
   - [Page 3 — Customer & Profitability Analysis](screenshots/powerbi/page3_customer_profitability.jpg)
3. **SQL Data Analysis:** Loaded the 5 Star Schema tables into MySQL ([`01_create_schema_and_tables.sql`](sql/01_create_schema_and_tables.sql), [`02_load_data.sql`](sql/02_load_data.sql)), verified `$0.0000` variance on `sales - profit = implied_cost` ([`03_data_validation_checks.sql`](sql/03_data_validation_checks.sql)), and answered commercial questions in [`04_exploratory_analysis.sql`](sql/04_exploratory_analysis.sql) and [`05_business_analysis_queries.sql`](sql/05_business_analysis_queries.sql).

Example query from [`sql/05_business_analysis_queries.sql`](sql/05_business_analysis_queries.sql) evaluating profit margin and loss-making line rates across discount bands:

```sql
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
```

---

## 5. Key Findings
1. **Overall Sales vs. Profit Margin (`2015–2018`):** Net sales totalled **`$2,296,919.49`** and net profit **`$286,409.08`** (`12.47%` profit margin; `$458.56` Average Order Value across `5,009` distinct orders), with **`1,870` loss-making order lines (`18.71%`)**.
2. **Discount Tiers & Profitability Association:**
   - `0% (No Discount)` (`4,798` lines): `$1,087,908.47` revenue, **`+$320,987.60`** profit (`29.51%` margin, `0.00%` loss rate).
   - `1%–20%` (`3,803` lines): `$846,522.24` revenue, `+$100,785.47` profit (`11.91%` margin, `13.75%` loss rate).
   - `21%–40%` (`459` lines): `$233,856.53` revenue, **`-$35,805.41`** net loss (`-15.31%` margin, `90.20%` loss rate).
   - `>40%` (`933` lines): `$128,632.25` revenue, **`-$99,558.59`** net loss (`-77.40%` margin, `100.00%` loss rate).
   *(Because this is observational sales history without experimental controls, these results establish an association rather than proving discounts alone cause every loss.)*
3. **Category & Sub-Category Performance:** **Technology** (`$836.2k`, `17.40%` margin) and **Office Supplies** (`$719.0k`, `17.04%`) generate `93.55%` of total profit. **Furniture** brings in `$741.7k` (`32.29%` of revenue) at just a `2.49%` margin, weighed down by losses in **Tables (`-$17,725.48`)** and **Bookcases (`-$3,472.56`)**.
4. **Regional Disparities:** **West** (`14.94%` margin, `$108.4k` profit) and **East** (`13.49%`, `$91.5k`) exceed the company average, whereas **Central** trails at **`7.92%` margin** (`$39.7k` profit, `24.04%` avg discount) alongside steep state losses in **Texas (`-$25,729.36`)** and **Illinois (`-$12,607.89`)**.
5. **High-Revenue vs. High-Profit Customers:** Top-revenue customer **Sean Miller** (`$25,043.05` sales, `24.67%` avg discount) finished at a **`-$1,980.74`** net loss, whereas **Tamara Chand** (`$19,052.22` sales, `11.67%` avg discount) delivered the highest net profit (**`+$8,981.32`**, `47.14%` margin).

---

## 6. Recommendations
*These recommendations are analytical proposals derived from historical order data, not implemented commercial policies.*

1. **Review Approvals for Discounts Above 20%:** Prioritize commercial margin checks on the `1,392` lines discounted above `20%`, which coincide with `-$135,364.00` in combined net losses.
2. **Audit Pricing & Freight Recovery on Furniture Loss Drivers:** Review vendor costs, shipping fees, and markdown rules on **Tables** (`63.64%` loss-line rate) and **Bookcases** (`47.81%` loss-line rate).
3. **Investigate State-Level Discount Policies:** Examine why Texas (`37.02%` avg discount), Illinois (`39.00%`), Ohio (`32.50%`), and Pennsylvania (`32.86%`) carry much higher average discounts than West Region (`10.93%`).
4. **Align Account Management Metrics with Gross Profit:** Track customer profit margin alongside sales revenue so high-volume accounts remain net positive.

---

## 7. How to Run
1. **Python (Optional data rebuild):**
   ```bash
   pip install -r python/requirements.txt
   python python/01_download_dataset.py
   python python/02_inspect_and_profile.py
   python python/03_clean_validate_and_export.py
   ```
2. **Excel:** Open [`excel/retail_sales_cleaning_and_qa.xlsx`](excel/retail_sales_cleaning_and_qa.xlsx) and press **`Ctrl + Alt + F9`** in Microsoft Excel to verify formula checks on `01_Data_Quality_Checks`.
3. **MySQL 8:** From the repository root directory, run:
   ```bash
   mysql --local-infile=1 -u root -p < sql/01_create_schema_and_tables.sql
   mysql --local-infile=1 -u root -p < sql/02_load_data.sql
   mysql -u root -p < sql/03_data_validation_checks.sql
   ```
   Then run `sql/04_exploratory_analysis.sql` and `sql/05_business_analysis_queries.sql`.
4. **Power BI Desktop:** Open `powerbi/retail_sales_analytics.pbip`, update `DataFolderPath` via **Home → Transform data → Edit parameters** to point to your local `data\processed` directory, and click **Refresh**.

---

## 8. Repository Structure
```text
retail-sales-analytics/
├── data/
│   ├── raw/                  # Unmodified superstore_orders.csv + download_manifest.json
│   ├── processed/            # Star Schema CSVs (dim_date, dim_customer, dim_product, dim_geography, fact_order_lines)
│   └── DATA_SOURCES.md
├── docs/                     # Requirements, data dictionary, cleaning/quality logs, insights, DAX & validation
├── excel/                    # Cleaning & QA Excel workbook
├── powerbi/                  # PBIP/TMDL/PBIR project, theme & POWER_BI_GUIDE.md
├── python/                   # Core Pandas scripts & requirements.txt
├── screenshots/
│   ├── excel/                # Excel formula validation & PivotTable screenshots
│   └── powerbi/              # Verified Power BI report screenshots (Pages 1-3)
├── sql/                      # MySQL 8 schema, relative load script, validation & analysis queries
└── README.md
```

---

## 9. Limitations and Attribution
- **Limitations:** US dollar currency only; excludes returns, customer acquisition costs, and pre-discount list prices (`implied_cost = Sales - Profit` is derived strictly by accounting identity); observational data shows associations rather than controlled causal experiments.
- **Attribution:** Public educational Sample Superstore dataset (originating from Tableau Public sample datasets), used solely for non-commercial analytics portfolio demonstration.
