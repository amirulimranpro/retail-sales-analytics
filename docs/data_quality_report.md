# Data Quality Report — Project 02

**Profiling Script:** `python/02_inspect_and_profile.py` & `python/03_clean_validate_and_export.py`  
**Raw File:** `data/raw/superstore_orders.csv` (`9,994` rows × `21` columns)  
**Policy:** Raw file preserved untouched. All 5 data quality issues below are **genuine source issues** found in the official public dataset (zero synthetic errors introduced).

---

## Summary of Real Data Quality Issues Found & Resolved

| Issue ID | Severity | Finding | Exact Count / Scope | Cleaning / Modelling Resolution |
|---|---|---|---|---|
| **DQ-P2-01** | Medium | UTF-8 Byte Order Mark (`\xef\xbb\xbf`) on header `Row ID` | 1 column header | Loaded explicitly with `encoding="utf-8-sig"` so `Row ID` is clean across Python, Excel & MySQL |
| **DQ-P2-02** | High | Exact business-duplicate transaction (`Row ID 3406` & `3407`: `US-2015-150119`, `FUR-CH-10002965`, `$281.372`, `-$12.0588`) | 1 duplicate row (`9,994` → `9,993`) | Removed duplicate `Row ID 3407` (`keep='first'`), logged exact before/after revenue (`-$281.37`) and profit (`+$12.06`) impact; preserved 7 legitimate split `(Order ID, Product ID)` lines with distinct quantities |
| **DQ-P2-03** | High | Non-unique `Product ID` natural key (`32` `Product ID`s mapped to 2 distinct `Product Name`s, e.g., `FUR-BO-10002213`) | 32 Product IDs (`1,862` IDs vs `1,894` unique SKUs) | Created integer surrogate PK **`product_key`** in `dim_product` on `(Product ID, Category, Sub-Category, Product Name)` so MySQL & Power BI maintain clean `1:*` integrity |
| **DQ-P2-04** | Medium | Missing `Postal Code` values (all `Burlington, Vermont`) + stripped leading zeros on 4-digit East Coast US ZIP codes | `11` NULLs + `438` 4-digit ZIPs | Left-padded valid 4-digit numeric ZIPs to 5 characters (`zfill(5)`); labelled the 11 missing Burlington VT codes transparently as `'MISSING'` (no guessed ZIP imputation) and keyed `dim_geography` via surrogate `geo_key` |
| **DQ-P2-05** | Info / Domain | Valid negative `Profit` values (`1,870` clean lines, `18.71%`) | `1,870` rows (min `-$6,599.98`) | **Retained** — genuine commercial losses driven by deep discounting (`100%` loss rate above `40%` discount), core to Business Question 5 |

---

## Verified Integrity Checks
- **Date Integrity:** `0` invalid dates; `0` rows where `Ship Date < Order Date` (`ship_days` ranges `0`–`7` days).
- **Customer & Region Integrity:** `0` `Customer ID`s mapped to >1 `Customer Name` or `Segment` (`793` clean customers); `0` `State`s mapped to >1 `Region` (`49` states across `4` regions).
- **Foreign Key Integrity:** `0` unmapped `product_key`, `geo_key`, `customer_id`, or `order_date` across all `9,993` clean rows.
