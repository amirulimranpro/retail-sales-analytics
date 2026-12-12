# Power BI Guide — Project 02 (`retail-sales-analytics`)

**Format:** Power BI Project (`powerbi/retail_sales_analytics.pbip`) using **TMDL** + **PBIR** in free **Power BI Desktop**.

## 1. Portable Data Connection (`DataFolderPath`)
All 5 Star Schema CSVs load from `data/processed/` via **`DataFolderPath`** (`expressions.tmdl`). After cloning to a new location, open `retail_sales_analytics.pbip` → **Home → Transform data → Edit parameters** → update `DataFolderPath` → **Refresh**.

## 2. Star Schema & Role-Playing Date Dimension
- `fact_order_lines` (`9,993` rows) links `*:1` to `dim_customer`, `dim_product` (surrogate `product_key`), `dim_geography` (surrogate `geo_key`), and `dim_date`:
  - **Active relationship:** `fact_order_lines[order_date]` → `dim_date[date_key]`
  - **Inactive relationship:** `fact_order_lines[ship_date]` → `dim_date[date_key]` (available via `USERELATIONSHIP` if shipping-date reporting is needed).

## 3. Key DAX Rules & Lessons Learned
- **Ratio-of-Sums Margin:** `Profit Margin (%) = DIVIDE([Total Profit], [Total Revenue])` (`12.47%`).
- **Distinct Order Count:** `Total Orders = DISTINCTCOUNT(fact_order_lines[order_id])` (`5,009`, not `9,993` lines).
- **Avoiding Circular Dependencies:** `discount_band` is sorted by calculated column `discount_band_sort`, which evaluates numeric `fact_order_lines[discount]` rather than referencing `discount_band` itself.

Full measure list: [`../docs/dax_measures.md`](../docs/dax_measures.md).
