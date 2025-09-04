# Medicare Part D Drug Spending ETL Pipeline

This project builds a reproducible **ETL pipeline** around the CMS Medicare Part D drug spending dataset.  
It demonstrates data engineering best practices: automation, organization, SQL transformations, and dashboarding.

---

## 🚀 Features
- **Automated setup** (`setup_env.sh`) → creates virtual environment and installs dependencies.
- **Reproducible data ingestion** (`download_data.sh`) → pulls the latest CMS Part D drug spending CSV.
- **Structured pipeline**:
  - Extract (Bash/Python)
  - Transform (SQL/Postgres)
  - Load (Postgres → Jupyter dashboard)
- **Clean project organization** (scripts, SQL, notebooks, data folders).

---

## 🛠️ Getting Started

### 1. Clone Repo
```bash
git clone https://github.com/<your-username>/medicare-partd-pipeline.git
cd medicare-partd-pipeline
```
### 2. Environment Setup
```
chmod +x setup_env.sh
./setup_env.sh
```
### 3. Download Data
```
chmod +x download_data.sh
./download_data.sh
```
### 4. Project Structure
```
.
├── data/               # raw + processed CSVs
├── notebooks/          # Jupyter Lab dashboards
├── scripts/            # ETL scripts (bash, python, sql)
├── setup_env.sh        # environment bootstrap
├── download_data.sh    # data ingestion script
└── README.md
```
### 5. TODO
- Build Airflow DAG to orchestrate ETL jobs.

- Add PostgreSQL schema + SQL transformations.

- Create interactive dashboard (Jupyter → Power BI/Streamlit).

- Automate regular updates (cron + Airflow scheduler).

# Usage
## Pipeline is: 
### setup -> download -> clean -> load

## Step 0: Setup (setup_env.sh)
Creates the project folder, virtual environment, and installs dependencies.

Make it executable:
```
chmod +x setup_env.sh
./setup_env.sh
```

## Step 1: Download (download_data.sh)
Grabs the CMS Part D drug spending CSV.
- Makes your workflow reproducible (big deal in analyst/data engineering culture). 
- If CMS updates the dataset, you just rerun download_data.sh.
- Shows employers you think about automation.
- Keeps your project organized (scripts, sql, notebooks, data folders).

Make it executable:
```
chmod +x download_data.sh
./download_data.sh
```

## Step 2: Clean (scripts/clean_to_long.py)
normalize CSV -> tidy long CSV

Make it executable:
```
chmod +x scripts/clean_to_long.py
```
## Step 3: DB Table (sql/01_schema.sql)

## Step 4: load CSV -> Postgres (scripts/load_to_postgres.py)
Make it executable:
```
chmod +x scripts/load_to_postgres.py
```
Tip: If you use a passworded Postgres, export once per shell:
export PARTD_DB_URL="postgresql+psycopg2://postgres:YOURPASS@localhost/partd"

### scripts/run_etl.sh (Orchestrator: clean -> schema -> load -> sanity query)
Make it executable:
```
chmod +x scripts/run_etl.sh
```

### How to Run:
```
# once
./setup_env.sh
./download_data.sh

# each time you want to rebuild/load
./scripts/run_etl.sh
```

You’ll finish with:

- data/partd_long.csv created

- partd DB with partd_spending table loaded

- A printed Top 10 by total spending sanity check

### Breakdown of reasoning

- We isolated clean → schema → load so each step can succeed/fail independently and be re-run without manual cleanup.

- CSV columns drift year-to-year; the cleaner auto-detects year-suffixed metrics, melts to tidy long, and standardizes the commonly used fields.

- Using an env var for DB URL lets you switch between local and future cloud DBs without code edits.

- The orchestrator makes your process reproducible (great interview talking point).

### Optional ideas / alternates

- Add a Makefile with targets clean, load, dashboard.

- Add a Metabase launcher script:
```
docker run -d -p 3000:3000 --name metabase metabase/metabase
```

- Extend run_etl.sh to export a CSV snapshot used directly by Metabase if you prefer file-based ingestion.

### Next step

- Drop in these four files and run: ./scripts/run_etl.sh.

- If you see any column mismatch or Postgres auth issue, paste the error and I’ll tweak the scripts fast.

- Next, we’ll add 3–4 Metabase cards and a Jupyter notebook with two charts to finish the portfolio piece.

## Short Summary - what are we doing?
- Picking a real dataset (Medicare Part D, very PBM-relevant).

- Building a working pipeline (bash -> Python -> SQL -> Postgres -> dashboard).

- Writing just enough code to ship results (Top 10 drugs, trends, visuals).

- Packaging it for your resume + website + GitHub.

### Run this manually, or with a makefile:
1. Run them step-by-step manually
(after making them executable), or

2. Use a Makefile to orchestrate them with simple commands like make setup, make download, make etl.

#### Manual:
First, make all scripts executable:
```
chmod +x setup_env.sh
chmod +x download_data.sh
chmod +x scripts/*.sh
```

Then, run in sequence:
```
./setup_env.sh
./download_data.sh
./scripts/run_etl.sh
```

That will:
- Create your env and install deps
- Download the CSV
- Normalize → create schema → load → run sanity SQL

#### Makefile:
Here’s a Makefile so you can just type make etl and it runs everything in order. The Makefile also spins up Jupyter straight from make notebook.
```
# Makefile for Part D Dashboard ETL

.PHONY: setup download etl notebook all

setup:
	chmod +x setup_env.sh
	./setup_env.sh

download:
	chmod +x download_data.sh
	./download_data.sh

etl:
	chmod +x scripts/run_etl.sh
	./scripts/run_etl.sh

notebook:
	# activate the venv and launch Jupyter Lab
	. .venv/bin/activate && jupyter lab

# Run the whole pipeline (setup → download → etl → notebook)
all: setup download etl notebook

```
Usage examples:
```
make setup     # sets up env + installs deps
make download  # grabs the CMS dataset
make etl       # runs full pipeline (clean → schema → load → sanity check)
make all       # runs everything
```

#### To run the Makefile:
- Run setup (once)
```
make setup
```
- Download dataset
```
make download
```
- Run full ETL (clean -> schema -> load -> dataset)
```
make etl
```
- Launch Jupyter Lab for analysis and charts
```
make notebook
```
- Do everything in one go (setup → download → etl → notebook):
```
make all
```

#### Starter Jupyter notebook: analysis.ipynb

It includes:

- A connection cell (to your Postgres partd DB).

- A query + table output: Top 10 drugs by total spending (latest year).

- A bar chart: visualizing those top 10 drugs.

- A trend query + line chart: spending trend for Humira (adalimumab).