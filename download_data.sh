#!/usr/bin/env bash
set -e

DATA_DIR=./data
URL="https://data.cms.gov/sites/default/files/2025-05/56d95a8b-138c-4b60-84a5-613fbab7197f/DSD_PTD_RY25_P04_V10_DY23_BGM.csv"

mkdir -p $DATA_DIR

echo "Downloading CMS Part D Drug Spending CSV..."
curl -L -o $DATA_DIR/partd_spending.csv "$URL"

echo "Download complete: $DATA_DIR/partd_spending.csv"
ls -lh $DATA_DIR/partd_spending.csv
