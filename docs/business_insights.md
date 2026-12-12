# Verified Business Insights & Recommendations — Project 02

**Project:** Retail Sales & Profitability Analysis (`retail-sales-analytics`)  
**Scope:** `9,993` clean order lines | `5,009` unique orders | `793` customers | `2015–2018` | Verified across Python & MySQL 8.4.9

---

## 1. Verified Key Findings

1. **Headline Commercial Performance (BQ1):** Total Revenue reached **`$2,296,919.49`** and Net Profit **`$286,409.08`** (`12.47%` overall margin; `$458.56` AOV across `5,009` orders). However, **`1,870` order lines (`18.71%`) lost money**, masking substantially stronger underlying profitability.
2. **Discount Bands & Lower Profitability (BQ5 — Strong Negative Association):**
   - `0% (No Discount)`: `4,798` lines, `$1,087,908.47` revenue, **`+$320,987.60` profit (`29.51%` margin, `0.0%` loss rate)**.
   - `1% - 20%`: `3,803` lines, `$846,522.24` revenue, `+$100,785.47` profit (`11.91%` margin, `13.75%` loss rate).
   - `21% - 40%`: `459` lines, `$233,856.53` revenue, **`-$35,805.41` LOSS (`-15.31%` margin, `90.20%` loss rate)**.
   - `> 40% (Deep Discount)`: `933` lines, `$128,632.25` revenue, **`-$99,558.59` LOSS (`-77.40%` margin, `100.00%` loss rate — every line in this band recorded a loss)**.
   - Order lines discounted above `20%` (`1,392` lines, `13.9%` of volume) coincide with **`-$135,364.00`** in combined net losses. *(Because this is observational sales data, it demonstrates a strong negative association rather than standalone causation—product mix, clearance pricing, and freight costs may also contribute.)*
3. **Product Category Margin Trap (BQ2):**
   - **Technology** (`$836.2k`, `$145.5k` profit, `17.40%` margin — `50.8%` of total company profit!) and **Office Supplies** (`$719.0k`, `$122.5k` profit, `17.04%` margin) drive `93.6%` of company profit. Hero sub-categories: **Copiers (`+$55,618`, `37.2%` margin, `0%` loss lines)**, **Phones (`+$44,516`)**, **Accessories (`+$41,937`)**, **Paper (`+$34,054`, `43.4%` margin)**.
   - **Furniture** generates `$741.7k` revenue (`32.3%` share) but only **`$18,463` profit (`2.49%` margin)** due to three net loss sub-categories: **Tables (`-$17,725.48`, `-8.56%` margin, `63.6%` loss lines, `26.1%` avg discount)**, **Bookcases (`-$3,472.56`, `-3.02%`)**, and **Supplies (`-$1,189.10`, `-2.55%`)**.
4. **Regional Underperformance & Loss-Making States (BQ3):**
   - **West** (`14.94%` margin, `$108.4k` profit, `10.9%` avg discount) and **East** (`13.49%`, `$91.5k`) outperform company average (`12.47%`).
   - **Central** generates more revenue than South (`$501.2k` vs `$391.7k`) yet ranks last in profit (`$39.7k`, **`7.92%` margin**, `31.9%` loss lines) alongside a **`24.0%` average discount** — with losses concentrated in **Texas (`-$25,729`, `37.0%` avg discount)** and **Illinois (`-$12,608`, `39.0%` avg discount)**. In East, **Ohio (`-$16,959`)** and **Pennsylvania (`-$15,560`)** also show heavy losses alongside `~33%` average discounts.
5. **Growth & Seasonality Trends (BQ4):** Revenue expanded `+51.5%` from 2015 (`$484.0k`) to 2018 (`$733.2k`, `+20.36%` YoY), while profit rose `+88.6%` (`$49.6k` → `$93.4k`). Strong Q4 (Sept–Dec) seasonality recurs every year (Nov 2018 peaked at `$118,448`).
6. **Customer Value Contrast — Revenue vs. Profit (BQ6):** **Sean Miller (`SM-20320`)** is the **#1 customer by Revenue (`$25,043.05`)** yet ranks **#786 of 793 by Profit (`-$1,980.74` net loss)** alongside a `24.7%` average discount. Conversely, **Tamara Chand (`TC-20980`)** is **#1 by Profit (`+$8,981.32`, `47.14%` margin)** followed by **Raymond Buch (`+$6,976.10`, `46.15%`)** and **Sanjit Chand (`+$5,757.41`, `40.71%`)**.

---

## 2. Strategic Business Recommendations
*(Proposed analytical actions based on the dataset—not implemented company changes.)*

1. **Pilot a 20% Discount Approval Gate:** Requiring margin-floor review above `20%` discount targets the `1,392` order lines currently coinciding with `-$135,364` in net losses.
2. **Restructure Furniture Pricing (Tables & Bookcases):** Audit shipping/fulfillment cost recovery and eliminate `>20%` promotional discounting on Tables (`63.6%` loss rate) and Bookcases (`47.8%` loss rate).
3. **Regional Pricing Turnaround in Texas, Ohio, Pennsylvania & Illinois:** Those four states alone account for `-$70,857` in cumulative losses on `33%–39%` average discounts—aligning their discount authority with West Region (`11%`) is a key lever to test for improving Central Region's margin.
4. **Shift Sales Incentives from Revenue to Gross Profit:** Compensating reps on top-line sales rewards unprofitable accounts like Sean Miller (`$25k` revenue / `-$2k` loss) over profitable accounts like Tamara Chand (`$19k` revenue / `+$9k` profit).
