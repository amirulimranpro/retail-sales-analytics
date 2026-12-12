"""
01_download_dataset.py
Downloads the public Sample Superstore transactional retail dataset into data/raw/
without modifying its contents, validates mandatory financial columns (Sales, Discount, Profit),
and logs SHA-256 provenance to data/raw/download_manifest.json.
"""

from __future__ import annotations

import hashlib
import io
import json
from datetime import datetime, timezone
from pathlib import Path
import pandas as pd
import requests

PROJECT_ROOT = Path(__file__).resolve().parent.parent
RAW_DIR = PROJECT_ROOT / "data" / "raw"
RAW_DIR.mkdir(parents=True, exist_ok=True)
DEST = RAW_DIR / "superstore_orders.csv"

CANDIDATE_URLS = [
    "https://raw.githubusercontent.com/mikemooreviz/superstore/master/superstore.csv",
    "https://raw.githubusercontent.com/jaegarbomb/TSF_GRIP/main/Retail_EDA/Superstore.csv",
    "https://raw.githubusercontent.com/ybifoundation/Dataset/main/Superstore.csv",
]

REQUIRED_COLS = {
    "Order ID", "Order Date", "Ship Date", "Customer ID", "Region",
    "Product ID", "Category", "Sub-Category", "Sales", "Quantity", "Discount", "Profit",
}


def sha256_bytes(b: bytes) -> str:
    return hashlib.sha256(b).hexdigest()


def main() -> None:
    for url in CANDIDATE_URLS:
        try:
            print(f"[TRYING] {url}")
            r = requests.get(url, timeout=45)
            if r.status_code != 200 or len(r.content) < 50000:
                print(f"  -> HTTP {r.status_code}, {len(r.content)} bytes (skipping)")
                continue
            # Inspect headers without altering raw bytes
            df = pd.read_csv(io.BytesIO(r.content), encoding="latin1", nrows=5)
            cols = set(df.columns)
            missing = REQUIRED_COLS - cols
            if missing:
                print(f"  -> Missing required columns: {sorted(missing)} (skipping)")
                continue
            DEST.write_bytes(r.content)
            digest = sha256_bytes(r.content)
            manifest = {
                "dataset_name": "Sample Superstore Transactional Retail Dataset",
                "source_url": url,
                "origin": "Tableau Public Educational Sample Dataset (public mirror)",
                "licence": "Public educational / portfolio benchmark dataset (non-commercial learning & portfolio use)",
                "retrieved_at_utc": datetime.now(timezone.utc).isoformat(),
                "filename": DEST.name,
                "bytes": len(r.content),
                "sha256": digest,
                "columns_detected": list(df.columns),
            }
            (RAW_DIR / "download_manifest.json").write_text(json.dumps(manifest, indent=2), encoding="utf-8")
            print(f"[OK] Downloaded {DEST.name} ({len(r.content):,} bytes, SHA-256: {digest[:12]}...)")
            print(f"     Columns ({len(df.columns)}): {list(df.columns)}")
            return
        except Exception as exc:
            print(f"  -> Error: {exc}")

    raise SystemExit("ERROR: Could not download a verified retail dataset from any candidate URL.")


if __name__ == "__main__":
    main()
