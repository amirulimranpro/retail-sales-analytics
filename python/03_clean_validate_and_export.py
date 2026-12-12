"""
03_clean_validate_and_export.py
Cleans data/raw/superstore_orders.csv (preserving raw unmodified), normalizes into a
relational Star Schema (dim_date, dim_customer, dim_product, dim_geography, fact_order_lines),
and outputs verified reference KPIs to data/processed/analytics_validation_results.json.
"""

from __future__ import annotations

import json
from pathlib import Path
import numpy as np
import pandas as pd

PROJECT_ROOT = Path(__file__).resolve().parent.parent
RAW_CSV = PROJECT_ROOT / "data" / "raw" / "superstore_orders.csv"
PROC_DIR = PROJECT_ROOT / "data" / "processed"
PROC_DIR.mkdir(parents=True, exist_ok=True)


def assign_discount_band(d: float) -> str:
    if d == 0:
        return "0% (No Discount)"
    if d <= 0.20:
        return "1% - 20%"
    if d <= 0.40:
        return "21% - 40%"
    return "> 40% (Deep Discount)"


def main() -> None:
    raw = pd.read_csv(RAW_CSV, encoding="utf-8-sig", dtype={"Postal Code": str})
    raw_rows = len(raw)
    raw_sales = float(raw["Sales"].sum())
    raw_profit = float(raw["Profit"].sum())

    df = raw.copy()

    # 1. Trim whitespace on string columns
    for col in df.select_dtypes(include=["object", "string"]).columns:
        df[col] = df[col].astype("string").str.strip()

    # 2. Remove exact business duplicates (excluding Row ID) -> removes Row ID 3407
    biz_cols = [c for c in df.columns if c != "Row ID"]
    dup_mask = df.duplicated(subset=biz_cols, keep="first")
    dropped_rows = int(dup_mask.sum())
    df = df.loc[~dup_mask].copy().reset_index(drop=True)

    # 3. Standardize dates & compute shipping lead time
    df["order_date_dt"] = pd.to_datetime(df["Order Date"])
    df["ship_date_dt"] = pd.to_datetime(df["Ship Date"])
    df["order_date"] = df["order_date_dt"].dt.strftime("%Y-%m-%d")
    df["ship_date"] = df["ship_date_dt"].dt.strftime("%Y-%m-%d")
    df["ship_days"] = (df["ship_date_dt"] - df["order_date_dt"]).dt.days.astype(int)

    # 4. Standardize Postal Code (pad 4-digit US East Coast ZIPs; label 11 missing Burlington VT transparently)
    df["postal_code_clean"] = (
        df["Postal Code"]
        .fillna("MISSING")
        .apply(lambda x: x.zfill(5) if x != "MISSING" and x.isdigit() and len(x) < 5 else x)
    )

    # 5. Derived financial & analytical attributes (strict accounting identity: implied_cost = Sales - Profit)
    df["implied_cost"] = (df["Sales"] - df["Profit"]).round(4)
    df["profit_margin_pct"] = np.where(df["Sales"] != 0, (df["Profit"] / df["Sales"]) * 100, np.nan).round(2)
    df["discount_band"] = df["Discount"].apply(assign_discount_band)
    df["is_loss_making"] = (df["Profit"] < 0).astype(int)

    # 6. Build dim_date (daily calendar covering full Order Date & Ship Date span)
    min_dt = min(df["order_date_dt"].min(), df["ship_date_dt"].min()).replace(month=1, day=1)
    max_dt = max(df["order_date_dt"].max(), df["ship_date_dt"].max())
    dates = pd.date_range(min_dt, max_dt, freq="D")
    dim_date = pd.DataFrame({"date_key": dates.strftime("%Y-%m-%d")})
    dim_date["year"] = dates.year
    dim_date["quarter"] = dates.quarter
    dim_date["year_quarter"] = dim_date["year"].astype(str) + "-Q" + dim_date["quarter"].astype(str)
    dim_date["month_num"] = dates.month
    dim_date["month_name"] = dates.strftime("%B")
    dim_date["month_short"] = dates.strftime("%b")
    dim_date["year_month"] = dates.strftime("%Y-%m")
    dim_date["day_of_week"] = dates.strftime("%A")

    # 7. Build dim_customer (793 unique customers)
    dim_customer = (
        df[["Customer ID", "Customer Name", "Segment"]]
        .drop_duplicates()
        .sort_values("Customer ID")
        .reset_index(drop=True)
        .rename(columns={"Customer ID": "customer_id", "Customer Name": "customer_name", "Segment": "segment"})
    )
    assert dim_customer["customer_id"].is_unique, "Customer ID is not unique!"

    # 8. Build dim_product with surrogate key product_key (handles 32 multi-name Product IDs cleanly!)
    dim_product = (
        df[["Product ID", "Category", "Sub-Category", "Product Name"]]
        .drop_duplicates()
        .sort_values(["Product ID", "Product Name"])
        .reset_index(drop=True)
        .rename(columns={
            "Product ID": "product_id",
            "Category": "category",
            "Sub-Category": "sub_category",
            "Product Name": "product_name",
        })
    )
    dim_product.insert(0, "product_key", range(1, len(dim_product) + 1))

    # 9. Build dim_geography with surrogate key geo_key
    dim_geo = (
        df[["Country", "Region", "State", "City", "postal_code_clean"]]
        .drop_duplicates()
        .sort_values(["Region", "State", "City", "postal_code_clean"])
        .reset_index(drop=True)
        .rename(columns={
            "Country": "country",
            "Region": "region",
            "State": "state",
            "City": "city",
            "postal_code_clean": "postal_code",
        })
    )
    dim_geo.insert(0, "geo_key", range(1, len(dim_geo) + 1))

    # 10. Map surrogate keys onto fact_order_lines
    df = df.merge(
        dim_product,
        left_on=["Product ID", "Category", "Sub-Category", "Product Name"],
        right_on=["product_id", "category", "sub_category", "product_name"],
        how="left",
    )
    df = df.merge(
        dim_geo,
        left_on=["Country", "Region", "State", "City", "postal_code_clean"],
        right_on=["country", "region", "state", "city", "postal_code"],
        how="left",
    )
    assert df["product_key"].isna().sum() == 0, "Unmapped product_key!"
    assert df["geo_key"].isna().sum() == 0, "Unmapped geo_key!"

    fact = pd.DataFrame({
        "row_id": df["Row ID"].astype(int),
        "order_id": df["Order ID"],
        "order_date": df["order_date"],
        "ship_date": df["ship_date"],
        "ship_days": df["ship_days"],
        "ship_mode": df["Ship Mode"],
        "customer_id": df["Customer ID"],
        "geo_key": df["geo_key"].astype(int),
        "product_key": df["product_key"].astype(int),
        "sales": df["Sales"].round(4),
        "quantity": df["Quantity"].astype(int),
        "discount": df["Discount"].round(4),
        "discount_band": df["discount_band"],
        "profit": df["Profit"].round(4),
        "implied_cost": df["implied_cost"],
        "profit_margin_pct": df["profit_margin_pct"],
        "is_loss_making": df["is_loss_making"],
    }).sort_values("row_id").reset_index(drop=True)

    # 11. Export Star Schema CSVs (explicit LF line endings for cross-platform MySQL LOAD DATA compatibility)
    dim_date.to_csv(PROC_DIR / "dim_date.csv", index=False, lineterminator="\n")
    dim_customer.to_csv(PROC_DIR / "dim_customer.csv", index=False, lineterminator="\n")
    dim_product.to_csv(PROC_DIR / "dim_product.csv", index=False, lineterminator="\n")
    dim_geo.to_csv(PROC_DIR / "dim_geography.csv", index=False, lineterminator="\n")
    fact.to_csv(PROC_DIR / "fact_order_lines.csv", index=False, lineterminator="\n")

    # 12. Compute Verified Reference Metrics for All 6 Business Questions
    full = fact.merge(dim_product, on="product_key").merge(dim_geo, on="geo_key").merge(dim_customer, on="customer_id")
    full["year"] = pd.to_datetime(full["order_date"]).dt.year

    total_rev = round(float(full["sales"].sum()), 2)
    total_prof = round(float(full["profit"].sum()), 2)
    total_orders = int(full["order_id"].nunique())
    total_qty = int(full["quantity"].sum())
    overall_margin = round((total_prof / total_rev) * 100, 2)
    aov = round(total_rev / total_orders, 2)

    cat_perf = (
        full.groupby("category", as_index=False)
        .agg(revenue=("sales", "sum"), profit=("profit", "sum"), orders=("order_id", "nunique"))
        .assign(margin_pct=lambda x: (x["profit"] / x["revenue"] * 100).round(2))
        .sort_values("profit", ascending=False)
    )
    subcat_perf = (
        full.groupby(["category", "sub_category"], as_index=False)
        .agg(revenue=("sales", "sum"), profit=("profit", "sum"), avg_discount=("discount", "mean"))
        .assign(margin_pct=lambda x: (x["profit"] / x["revenue"] * 100).round(2))
        .sort_values("profit", ascending=False)
    )
    reg_perf = (
        full.groupby("region", as_index=False)
        .agg(revenue=("sales", "sum"), profit=("profit", "sum"), orders=("order_id", "nunique"), avg_discount=("discount", "mean"))
        .assign(margin_pct=lambda x: (x["profit"] / x["revenue"] * 100).round(2))
        .sort_values("profit", ascending=False)
    )
    yr_perf = (
        full.groupby("year", as_index=False)
        .agg(revenue=("sales", "sum"), profit=("profit", "sum"), orders=("order_id", "nunique"))
        .assign(margin_pct=lambda x: (x["profit"] / x["revenue"] * 100).round(2))
    )
    disc_perf = (
        full.groupby("discount_band", as_index=False)
        .agg(lines=("row_id", "count"), revenue=("sales", "sum"), profit=("profit", "sum"), loss_lines=("is_loss_making", "sum"))
        .assign(
            margin_pct=lambda x: (x["profit"] / x["revenue"] * 100).round(2),
            loss_rate_pct=lambda x: (x["loss_lines"] / x["lines"] * 100).round(2),
        )
    )
    top_custs_rev = (
        full.groupby(["customer_id", "customer_name", "segment"], as_index=False)
        .agg(revenue=("sales", "sum"), profit=("profit", "sum"), orders=("order_id", "nunique"))
        .sort_values("revenue", ascending=False)
        .head(5)
    )
    top_custs_prof = (
        full.groupby(["customer_id", "customer_name", "segment"], as_index=False)
        .agg(revenue=("sales", "sum"), profit=("profit", "sum"), orders=("order_id", "nunique"))
        .sort_values("profit", ascending=False)
        .head(5)
    )

    summary = {
        "reconciliation": {
            "raw_rows": raw_rows,
            "dropped_business_duplicates": dropped_rows,
            "clean_rows": len(fact),
            "raw_sales_usd": round(raw_sales, 2),
            "clean_sales_usd": total_rev,
            "raw_profit_usd": round(raw_profit, 2),
            "clean_profit_usd": total_prof,
            "dim_date_rows": len(dim_date),
            "dim_customer_rows": len(dim_customer),
            "dim_product_rows": len(dim_product),
            "dim_geography_rows": len(dim_geo),
        },
        "overall_kpis": {
            "total_revenue_usd": total_rev,
            "total_profit_usd": total_prof,
            "profit_margin_pct": overall_margin,
            "total_orders": total_orders,
            "total_quantity": total_qty,
            "avg_order_value_usd": aov,
            "loss_making_lines": int(full["is_loss_making"].sum()),
            "loss_making_line_pct": round(float(full["is_loss_making"].mean() * 100), 2),
        },
        "by_category": cat_perf.round(2).to_dict(orient="records"),
        "top5_subcategories_by_profit": subcat_perf.head(5).round(2).to_dict(orient="records"),
        "bottom3_subcategories_by_profit": subcat_perf.tail(3).round(2).to_dict(orient="records"),
        "by_region": reg_perf.round(2).to_dict(orient="records"),
        "by_year": yr_perf.round(2).to_dict(orient="records"),
        "by_discount_band": disc_perf.round(2).to_dict(orient="records"),
        "top5_customers_by_revenue": top_custs_rev.round(2).to_dict(orient="records"),
        "top5_customers_by_profit": top_custs_prof.round(2).to_dict(orient="records"),
    }

    (PROC_DIR / "analytics_validation_results.json").write_text(json.dumps(summary, indent=2), encoding="utf-8")
    print(json.dumps(summary, indent=2))


if __name__ == "__main__":
    main()
