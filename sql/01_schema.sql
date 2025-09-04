CREATE TABLE IF NOT EXISTS partd_spending (
  id SERIAL PRIMARY KEY,
  brand_name TEXT,
  generic_name TEXT,
  manufacturer TEXT,
  num_manufacturers INT,
  year INT NOT NULL,
  total_spending NUMERIC,
  total_dosage_units NUMERIC,
  total_claims NUMERIC,
  total_beneficiaries NUMERIC,
  avg_spend_per_claim NUMERIC,
  avg_spend_per_bene NUMERIC,
  avg_spend_per_dose_weighted NUMERIC,
  outlier_flag INT,
  pct_change_spend_per_dose_prior_year NUMERIC,
  cagr_spend_per_dose_5yr NUMERIC
);

CREATE INDEX IF NOT EXISTS idx_partd_year ON partd_spending(year);
CREATE INDEX IF NOT EXISTS idx_partd_brand ON partd_spending(brand_name);
CREATE INDEX IF NOT EXISTS idx_partd_generic ON partd_spending(generic_name);
