# Quality Assurance & Validation Report — Retail Sales & Profitability Analysis

**Verification Statuses:** **`PASS`** | **`FAIL`** | **`NOT TESTED`** (untested checks are never marked as passed).

---

| Check ID | Domain | Verification Check | Status | Evidence |
|---|---|---|---|---|
| **QA-01** | Data Acquisition | Public dataset provenance, financial columns (`Sales`, `Discount`, `Profit`), SHA-256 checksum | **PASS** | `data/raw/superstore_orders.csv` (`2,307,012` bytes) preserved with `download_manifest.json` |
| **QA-02** | Data Profiling | Audited real issues: UTF-8 BOM, `1` duplicate (`Row ID 3407`), `32` multi-name `Product ID`s, `11` NULL ZIPs, `438` 4-digit ZIPs | **PASS** | Verified via `python/02_inspect_and_profile.py` |
| **QA-03** | Star Schema Export | `dim_date=1,466`, `dim_customer=793`, `dim_product=1,894`, `dim_geography=632`, `fact_order_lines=9,993` | **PASS** | `0` unmapped foreign keys |
| **QA-04** | Excel Build | 9-sheet `.xlsx` OOXML creation & formula verification | **PASS** | `excel/retail_sales_cleaning_and_qa.xlsx` validated |
| **QA-05** | Excel Runtime & PivotTable | Verify `DQ-01`–`DQ-07` in Excel and build Discount Band PivotTable | **PASS** | Verified in Excel screenshots (`01_data_quality_checks.jpg`, `02_pivottable_discount_bands.jpg`): `DQ-01`–`DQ-07` `PASS`; PivotTable matches `$2,296,919.49` sales / `$286,409.08` profit |
| **QA-06** | MySQL 8 Execution | Run `sql/01`–`05` from repo root against MySQL `8.4.9` | **PASS** | `5/5` row counts matched; `$2,296,919.49` sales, `$286,409.08` profit, `0.0000` diff |
| **QA-07** | Power BI Model & Report | 6-table TMDL schema, `DataFolderPath` parameter, `15` DAX measures, 3 PBIR pages | **PASS** | Visuals reconciled to MySQL (`12.47%` margin, `5,009` orders, `793` customers); screenshots in `screenshots/powerbi/` |
