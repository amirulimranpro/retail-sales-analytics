"""
02_inspect_and_profile.py
Profiles data/raw/superstore_orders.csv for encoding, schema, missing values,
exact & business-key duplicates, date validity, dimension key cardinality conflicts,
and financial distributions without altering the raw file.
"""

from __future__ import annotations

import json
from pathlib import Path
import pandas as pd

PROJECT_ROOT = Path(__file__).resolve().parent.parent
RAW_CSV = PROJECT_ROOT / "data" / "raw" / "superstore_orders.csv"
PROC_DIR = PROJECT_ROOT / "data" / "processed"
PROC_DIR.mkdir(parents=True, exist_ok=True)


def main() -> None:
    # Detect UTF-8 BOM & encoding
    raw_bytes = RAW_CSV.read_bytes()
    has_bom = raw_bytes.startswith(b"\xef\xbb\xbf")
    print(f"Raw file size: {len(raw_bytes):,} bytes | UTF-8 BOM present: {has_bom}")

    try:
        df = pd.read_csv(RAW_CSV, encoding="utf-8-sig", dtype={"Postal Code": str})
        enc_used = "utf-8-sig"
    except UnicodeDecodeError:
        df = pd.read_csv(RAW_CSV, encoding="latin1", dtype={"Postal Code": str})
        enc_used = "latin1"
    print(f"Loaded cleanly with encoding: {enc_used}")
    print(f"Shape: {df.shape[0]:,} rows x {df.shape[1]} columns")
    print("Columns:", list(df.columns))

    print("\n--- Null Counts & Distinct Values ---")
    for col in df.columns:
        nulls = int(df[col].isna().sum())
        uniq = int(df[col].nunique(dropna=True))
        print(f"  {col:<18} dtype={str(df[col].dtype):<10} nulls={nulls:<5} unique={uniq:<6} sample={df[col].dropna().iloc[0]}")

    # Duplicate checks
    exact_dups = int(df.duplicated().sum())
    no_rowid_cols = [c for c in df.columns if c != "Row ID"]
    business_dups = int(df.duplicated(subset=no_rowid_cols).sum())
    ord_prod_dups = int(df.duplicated(subset=["Order ID", "Product ID"]).sum())
    print(f"\nExact duplicate rows (all cols): {exact_dups}")
    print(f"Business-duplicate rows (excl. Row ID): {business_dups}")
    if business_dups > 0:
        print("Business duplicate rows detail:")
        print(df[df.duplicated(subset=no_rowid_cols, keep=False)][["Row ID", "Order ID", "Order Date", "Customer ID", "Product ID", "Sales", "Quantity", "Discount", "Profit"]].to_string(index=False))
    print(f"Duplicate (Order ID, Product ID) pairs: {ord_prod_dups}")

    # Date checks
    ord_dt = pd.to_datetime(df["Order Date"], errors="coerce")
    shp_dt = pd.to_datetime(df["Ship Date"], errors="coerce")
    bad_ord = int(ord_dt.isna().sum())
    bad_shp = int(shp_dt.isna().sum())
    ship_before_ord = int((shp_dt < ord_dt).sum())
    print(f"\nOrder Date range: {ord_dt.min().strftime('%Y-%m-%d')} to {ord_dt.max().strftime('%Y-%m-%d')} (invalid: {bad_ord})")
    print(f"Ship Date range : {shp_dt.min().strftime('%Y-%m-%d')} to {shp_dt.max().strftime('%Y-%m-%d')} (invalid: {bad_shp})")
    print(f"Rows where Ship Date < Order Date: {ship_before_ord}")

    # Relational normalization integrity checks (CRITICAL for Star Schema!)
    prod_name_per_id = df.groupby("Product ID")["Product Name"].nunique()
    multi_name_prods = prod_name_per_id[prod_name_per_id > 1]
    cust_name_per_id = df.groupby("Customer ID")["Customer Name"].nunique()
    multi_name_custs = cust_name_per_id[cust_name_per_id > 1]
    cust_seg_per_id = df.groupby("Customer ID")["Segment"].nunique()
    multi_seg_custs = cust_seg_per_id[cust_seg_per_id > 1]
    state_reg = df.groupby("State")["Region"].nunique()
    multi_reg_states = state_reg[state_reg > 1]
    print(f"\nProduct IDs mapped to >1 Product Name: {len(multi_name_prods)}")
    print(f"Customer IDs mapped to >1 Customer Name: {len(multi_name_custs)}")
    print(f"Customer IDs mapped to >1 Segment: {len(multi_seg_custs)}")
    print(f"States mapped to >1 Region: {len(multi_reg_states)}")
    if len(multi_name_prods) > 0:
        sample_pid = multi_name_prods.index[0]
        print(f"  Example multi-name Product ID ({sample_pid}): {df[df['Product ID']==sample_pid]['Product Name'].unique().tolist()}")

    # Postal code length check
    pc_lens = df["Postal Code"].dropna().str.len().value_counts().to_dict()
    print(f"Postal Code string lengths (non-null): {pc_lens}")
    if df["Postal Code"].isna().sum() > 0:
        print("Rows with NULL Postal Code:")
        print(df[df["Postal Code"].isna()][["City", "State", "Region"]].value_counts())

    # Financial summary
    print("\n--- Financial Summary ---")
    print(df[["Sales", "Quantity", "Discount", "Profit"]].describe().round(2).to_string())
    print(f"Total Sales : ${df['Sales'].sum():,.2f}")
    print(f"Total Profit: ${df['Profit'].sum():,.2f}")
    print(f"Profit Margin: {(df['Profit'].sum()/df['Sales'].sum())*100:.2f}%")
    print(f"Loss-making order lines (Profit < 0): {int((df['Profit'] < 0).sum()):,} ({(df['Profit'] < 0).mean()*100:.2f}%)")
    print(f"Distinct Regions: {sorted(df['Region'].unique().tolist())}")
    print(f"Distinct Categories: {sorted(df['Category'].unique().tolist())}")
    print(f"Distinct Segments: {sorted(df['Segment'].unique().tolist())}")

    summary = {
        "rows": int(len(df)),
        "columns": list(df.columns),
        "encoding": enc_used,
        "has_utf8_bom": has_bom,
        "exact_duplicates": exact_dups,
        "business_duplicates_excl_rowid": business_dups,
        "order_product_duplicates": ord_prod_dups,
        "null_counts": {c: int(df[c].isna().sum()) for c in df.columns},
        "order_date_min": ord_dt.min().strftime("%Y-%m-%d"),
        "order_date_max": ord_dt.max().strftime("%Y-%m-%d"),
        "ship_before_order": ship_before_ord,
        "multi_name_product_ids": int(len(multi_name_prods)),
        "multi_name_customer_ids": int(len(multi_name_custs)),
        "postal_code_lengths": pc_lens,
    }
    (PROC_DIR / "profile_summary.json").write_text(json.dumps(summary, indent=2), encoding="utf-8")


if __name__ == "__main__":
    main()
