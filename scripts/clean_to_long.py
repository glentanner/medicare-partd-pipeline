#!/usr/bin/env python3
import pandas as pd
from pathlib import Path
import sys

SRC = Path("data/partd_spending.csv")
OUT = Path("data/partd_long.csv")
SAMPLE = Path("data/long_sample.csv")

if not SRC.exists():
    print(f"ERROR: {SRC} not found. Run ./download_data.sh first.", file=sys.stderr)
    sys.exit(1)

df = pd.read_csv(SRC, low_memory=False)
df.columns = [c.strip() for c in df.columns]

# Keep any non-year columns as IDs; melt all *_YYYY columns
possible_years = [str(y) for y in range(2015, 2031)]
id_cols = []
metric_cols = []
for c in df.columns:
    # heuristic: anything ending with a 4-digit year is a metric column
    if any(c.endswith("_"+y) for y in possible_years):
        metric_cols.append(c)
    else:
        id_cols.append(c)

# Friendly renames if present
rename_map = {
    "Brnd_Name":"brand_name",
    "Gnrc_Name":"generic_name",
    "Mftr_Name":"manufacturer",
    "Tot_Mftr":"num_manufacturers"
}
for k,v in rename_map.items():
    if k in df.columns:
        df = df.rename(columns={k:v})
        # keep friendly names in id_cols if needed
        if k in id_cols:
            id_cols[id_cols.index(k)] = v

# Melt to long
m = df.melt(id_vars=id_cols, value_vars=metric_cols,
            var_name="metric_year", value_name="value")

# Extract year as last 4 digits; metric name = column minus suffix _YYYY
m["year"] = m["metric_year"].str.extract(r"(\d{4})").astype(int)
m["metric"] = m["metric_year"].str.replace(r"_\d{4}$", "", regex=True)

long = m.pivot_table(index=id_cols+["year"], columns="metric", values="value", aggfunc="first").reset_index()
long.columns.name = None

# Standardize known metric names if they exist
colmap = {
    "Tot_Spndng": "total_spending",
    "Tot_Clms": "total_claims",
    "Tot_Benes": "total_beneficiaries",
    "Tot_Dsg_Unts": "total_dosage_units",
    "Avg_Spnd_Per_Clm": "avg_spend_per_claim",
    "Avg_Spnd_Per_Bene": "avg_spend_per_bene",
    "Avg_Spnd_Per_Dsg_Unt_Wghtd": "avg_spend_per_dose_weighted",
    "Outlier_Flag": "outlier_flag",
    "Chg_Avg_Spnd_Per_Dsg_Unt": "pct_change_spend_per_dose_prior_year",
    "CAGR_Avg_Spnd_Per_Dsg_Unt": "cagr_spend_per_dose_5yr"
}
long = long.rename(columns={k:v for k,v in colmap.items() if k in long.columns})

# Ensure numeric
numeric_targets = list(colmap.values())
for c in numeric_targets:
    if c in long.columns:
        long[c] = pd.to_numeric(long[c], errors="coerce")

# Write outputs
long.to_csv(OUT, index=False)
long.sample(min(10, len(long))).to_csv(SAMPLE, index=False)
print(f"Wrote: {OUT}  (rows={len(long)})")
print(f"Wrote: {SAMPLE}")
