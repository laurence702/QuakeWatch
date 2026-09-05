# QuakeWatch

Databricks Medallion lakehouse over live USGS seismic feeds — Delta Lake, PySpark, Airflow, Streamlit.

```mermaid
flowchart LR
  A[USGS live feed] --> B[Bronze<br/>raw JSON]
  B --> C[Silver<br/>cleaned Delta tables]
  C --> D[Gold<br/>aggregated metrics]
  D --> E[Streamlit<br/>geospatial dashboard]
  F[(Airflow DAGs)] -.orchestrates.-> B & C & D
```

![Geospatial dashboard — magnitude-filtered world map with earthquake list and daily event count chart](dashboard.png)

## What it does

Ingests live earthquake data from the [USGS GeoJSON Feed](https://earthquake.usgs.gov/earthquakes/feed/v1.0/geojson.php) on a schedule, refines it through Bronze → Silver → Gold Delta Lake layers, triggers magnitude-threshold alerts for significant events (M 5.0+), and serves the results through an interactive Streamlit dashboard with a geospatial map, filterable event list, and time-series chart.

## Architecture

| Layer | Path | What happens |
|---|---|---|
| **Bronze** | `data/bronze/` | Raw JSON fetched from USGS, timestamped, written as-is |
| **Silver** | `data/silver/` | Parsed into tabular Parquet — magnitude, location, depth, time — archived after processing |
| **Gold** | `data/gold/` | Filtered to M ≥ 5.0; deduplicated alert log |
| **Orchestration** | `dags/` | Airflow DAGs schedule ingest → process → analyse, with retries |
| **Dashboard** | `src/dashboard.py` | Streamlit + Plotly: world map, data table, daily bar chart |

## Stack

`Python 3` · `Apache Airflow` · `Delta Lake` · `PySpark` · `Parquet` · `Streamlit` · `Plotly` · `Databricks` · `Docker`

## Running locally

```bash
# 1. Create and activate a virtual environment
python -m venv .venv && source .venv/bin/activate

# 2. Install dependencies
pip install -r requirements.txt

# 3. Fetch initial data
python src/ingest_data.py

# 4. Process into Silver layer
python src/process_data.py

# 5. Analyse and generate Gold / alerts
python src/analyze_and_alert.py

# 6. Launch the dashboard
streamlit run src/dashboard.py
```

For the full Airflow-orchestrated version, see `docker-compose.yml`.

## Project context

Built as part of a structured data-engineering programme — converting coursework into a production-shaped, open-source repository rather than a notebook. The architecture mirrors a Microsoft Fabric Medallion pipeline; this version runs on open-source tooling so the design decisions are visible.
