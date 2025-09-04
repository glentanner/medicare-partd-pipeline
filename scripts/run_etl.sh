#!/usr/bin/env bash
set -euo pipefail

# --- Resolve project root no matter where we run from ---
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

echo "ROOT: $ROOT"
echo "PWD:  $(pwd)"

# --- Use the project's venv Python (avoid conda/aliases) ---
PY="$ROOT/.venv/bin/python"
if [[ ! -x "$PY" ]]; then
  echo "ERROR: .venv Python not found. Run ./setup_env.sh first." >&2
  exit 1
fi
echo "Using Python: $("$PY" -V)"

# --- DB config (TCP to avoid peer auth issues) ---
DB="${DB:-partd}"
PGHOST="${PGHOST:-localhost}"
PGUSER="${PGUSER:-postgres}"
PSQL="psql -h $PGHOST -U $PGUSER -d $DB -v ON_ERROR_STOP=1"

# Optional: if your Postgres user has a password, export PGPASSWORD or set PARTD_DB_URL before running.
#   export PGPASSWORD='YourStrongPW'
#   export PARTD_DB_URL="postgresql+psycopg2://$PGUSER:YourStrongPW@$PGHOST/$DB"

echo "==> Normalizing CSV to tidy long format"
"$PY" scripts/clean_to_long.py

echo "==> Ensuring database '$DB' exists"
# createdb exits non-zero if DB exists; swallow that
createdb -h "$PGHOST" -U "$PGUSER" "$DB" 2>/dev/null || true

echo "==> Applying schema"
$PSQL -f sql/01_schema.sql

echo "==> Loading data into Postgres"
"$PY" scripts/load_to_postgres.py

echo "==> Sanity check: Top 10 by total_spending (latest year)"
$PSQL <<'SQL'
WITH latest AS (SELECT MAX(year) y FROM partd_spending)
SELECT brand_name, generic_name, total_spending
FROM partd_spending p, latest
WHERE p.year = latest.y
ORDER BY total_spending DESC NULLS LAST
LIMIT 10;
SQL

echo "ETL complete."
