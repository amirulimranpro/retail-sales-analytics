# Data Sources & Provenance — Project 02

**Project:** Retail Sales & Profitability Analysis (`retail-sales-analytics`)  
**Retrieval Date:** 2026-12-12 (UTC)  
**Dataset Name:** Sample Superstore Transactional Retail Dataset  
**Original Source / Mirror URL:** `https://raw.githubusercontent.com/mikemooreviz/superstore/master/superstore.csv`  
**Originating Provider:** Tableau Public Sample Dataset (standard educational/BI benchmark retail orders dataset)  
**Licence:** Public educational & portfolio benchmark dataset (free for non-commercial analytics, BI training, and portfolio demonstration)  

---

## Dataset Profile Summary

| Field | Details |
|---|---|
| **Raw File Path** | `data/raw/superstore_orders.csv` (2,307,012 bytes, SHA-256: `39dc0f3bd5ab...`) |
| **Raw Coverage** | Order Dates: `2015-01-03` to `2018-12-30` (4 full calendar years) \| Ship Dates: `2015-01-07` to `2019-01-05` |
| **Raw Grain** | 1 row per order line item (`Row ID`), spanning `5,009` unique orders, `793` customers, `1,894` distinct `(Product ID, Product Name)` SKUs, and `632` US geographic locations (`4` regions, `49` states, `531` cities) |
| **Row / Column Count** | Raw: `9,994` rows × `21` columns \| Clean: `9,993` rows (`1` exact business-duplicate removed: `Row ID 3407`) |
| **Financial Fields** | `Sales` (USD revenue after line discount), `Quantity` (units), `Discount` (decimal `0.00`–`0.80`), `Profit` (USD net line profit/loss). `implied_cost = Sales - Profit` is derived strictly by accounting identity (zero invented financials). |
| **Known Limitations** | US-denominated retail benchmark (USD `$`, not MYR); lacks customer acquisition cost (CAC), return/refund flags, unit list price pre-discount, and inventory carrying costs. Contains genuine source-system quirks: UTF-8 BOM header, `1` duplicate order line (`Row ID 3406/3407`), `32` `Product ID`s reused across multiple `Product Name`s, `438` 4-digit East Coast ZIPs missing leading zeros, and `11` missing `Postal Code` records in Burlington, Vermont. |

Full download timestamp and SHA-256 digest are preserved in `data/raw/download_manifest.json`.
