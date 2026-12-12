# DAX Measures Specification — Retail Sales & Profitability Analysis

**Model:** Star Schema (`dim_date`, `dim_customer`, `dim_product`, `dim_geography` → `fact_order_lines`)  
**Key Guardrails:**
1. `Profit Margin (%)` is ALWAYS `DIVIDE([Total Profit], [Total Revenue])` (ratio of sums, never averaged across rows).
2. `Total Orders` uses `DISTINCTCOUNT(fact_order_lines[order_id])` (`5,009`), never `COUNTROWS` (`9,993` lines).
3. `Average Order Value` uses `[Total Revenue] / [Total Orders]` (`$458.56`).

| Measure | Folder | DAX Expression | Verified Value |
|---|---|---|---|
| `Total Revenue` | `01. Core Financials` | `SUM(fact_order_lines[sales])` | `$2,296,919` |
| `Total Profit` | `01. Core Financials` | `SUM(fact_order_lines[profit])` | `$286,409` |
| `Implied Cost` | `01. Core Financials` | `SUM(fact_order_lines[implied_cost])` | `$2,010,510` |
| `Profit Margin (%)` | `01. Core Financials` | `DIVIDE([Total Profit], [Total Revenue])` | `12.47%` |
| `Total Orders` | `02. Orders & Volume` | `DISTINCTCOUNT(fact_order_lines[order_id])` | `5,009` |
| `Total Units Sold` | `02. Orders & Volume` | `SUM(fact_order_lines[quantity])` | `37,871` |
| `Average Order Value` | `02. Orders & Volume` | `DIVIDE([Total Revenue], [Total Orders])` | `$458.56` |
| `Avg Ship Days` | `02. Orders & Volume` | `AVERAGE(fact_order_lines[ship_days])` | `4.0 days` |
| `Revenue YoY (%)` | `03. Time Intelligence` | `VAR PY = CALCULATE([Total Revenue], SAMEPERIODLASTYEAR(dim_date[date_key])) RETURN DIVIDE([Total Revenue] - PY, PY)` | `+20.36%` (2018) |
| `Profit YoY (%)` | `03. Time Intelligence` | `VAR PY = CALCULATE([Total Profit], SAMEPERIODLASTYEAR(dim_date[date_key])) RETURN DIVIDE([Total Profit] - PY, PY)` | `+14.24%` (2018) |
| `Average Discount (%)` | `04. Discount & Risk` | `AVERAGE(fact_order_lines[discount])` | `15.62%` |
| `Loss-Making Lines` | `04. Discount & Risk` | `CALCULATE(COUNTROWS(fact_order_lines), fact_order_lines[is_loss_making] = 1)` | `1,870` |
| `Loss Line Rate (%)` | `04. Discount & Risk` | `DIVIDE([Loss-Making Lines], COUNTROWS(fact_order_lines))` | `18.71%` |
| `Active Customers` | `05. Customer Value` | `DISTINCTCOUNT(fact_order_lines[customer_id])` | `793` |
| `Profit per Customer` | `05. Customer Value` | `DIVIDE([Total Profit], [Active Customers])` | `$361.17` |
