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
