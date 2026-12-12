# Data Cleaning & Transformation Log — Project 02

**Execution Date:** 2026-12-12  
**Script:** `python/03_clean_validate_and_export.py`

| Metric | Raw (`superstore_orders.csv`) | Clean (`fact_order_lines.csv`) | Variance | Reason |
|---|---:|---:|---:|---|
| **Rows** | `9,994` | `9,993` | `-1` | Removed exact business duplicate `Row ID 3407` (`US-2015-150119`, identical to `Row ID 3406`) |
| **Total Sales (USD)** | `$2,297,200.86` | `$2,296,919.49` | `-$281.37` | Exact sales value of removed duplicate line `Row ID 3407` |
| **Total Profit (USD)** | `$286,397.02` | `$286,409.08` | `+$12.06` | Duplicate line `Row ID 3407` carried a `-$12.06` loss |

## Step-by-Step Cleaning Decisions
1. **UTF-8 BOM Stripping:** Loaded raw CSV with `utf-8-sig` so column 1 cleanly reads `Row ID`.
2. **Whitespace Trimming:** Applied `.str.strip()` to all text columns to guarantee clean joins.
3. **Deduplication:** Dropped `1` exact duplicate across all 20 business attributes (`Row ID 3407`). Retained `7` other `(Order ID, Product ID)` pairs whose quantities/sales differed (valid split lines).
4. **Postal Code Standardization:** Left-padded `438` 4-digit US East Coast ZIPs with leading `'0'` (`zfill(5)`), and explicitly labelled `11` NULL Burlington, Vermont ZIPs as `'MISSING'` instead of guessing.
5. **Relational Normalization:** Split flat 21-column source into 4 conformed dimensions (`dim_date` `1,466`, `dim_customer` `793`, `dim_product` `1,894` via surrogate `product_key`, `dim_geography` `632` via surrogate `geo_key`) and `fact_order_lines` (`9,993`).
6. **Analytical Enrichments:** Derived `ship_days`, `implied_cost = sales - profit`, `discount_band`, `profit_margin_pct`, and `is_loss_making` without fabricating any missing financial records.
