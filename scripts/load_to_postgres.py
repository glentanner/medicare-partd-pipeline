#!/usr/bin/env python3
import pandas as pd
from sqlalchemy import create_engine
import os
import sys

CSV = "data/partd_long.csv"

# Use env var if set, else default to local postgres without password
DB_URL = os.getenv("PARTD_DB_URL", "postgresql+psycopg2://postgres:@localhost/partd")

if not os.path.exists(CSV):
    print("ERROR: data/partd_long.csv not found. Run scripts/clean_to_long.py first.", file=sys.stderr)
    sys.exit(1)

df = pd.read_csv(CSV)

# keep only known table columns; ignore any extras gracefully
keep = [
 "brand_name","generic_name","manufacturer","num_manufacturers","year",
 "total_spending","total_dosage_units","total_claims","total_beneficiaries",
 "avg_spend_per_claim","avg_spend_per_bene","avg_spend_per_dose_weighted",
 "outlier_flag","pct_change_spend_per_dose_prior_year","cagr_spend_per_dose_5yr"
]
cols = [c for c in keep if c in df.columns]
df = df[cols]

engine = create_engine(DB_URL)
df.to_sql("partd_spending", engine, if_exists="append", index=False, method="multi", chunksize=5000)
print(f"Loaded rows: {len(df)} into {DB_URL}")
