#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(pwd)"
echo "Project: $PROJECT_DIR"

SYS_PY="/usr/bin/python3"   # force system Python, not conda/alias

if [[ ! -x "$SYS_PY" ]]; then
  echo "ERROR: $SYS_PY not found." >&2
  exit 1
fi

# Ensure venv module present
if ! "$SYS_PY" -m venv --help >/dev/null 2>&1; then
  echo "Installing python3-venv..."
  sudo apt-get update && sudo apt-get install -y python3-venv
fi

# Clean incomplete venvs
if [[ -d ".venv" && ! -x ".venv/bin/python" ]]; then
  echo "Removing incomplete .venv"
  rm -rf .venv
fi

echo "Creating virtual environment with $SYS_PY"
"$SYS_PY" -m venv .venv

echo "Activating venv and installing deps..."
source .venv/bin/activate
python -V
pip install --upgrade pip
pip install pandas sqlalchemy psycopg2-binary jupyterlab matplotlib

echo "Venv ready at $(realpath .venv)"
