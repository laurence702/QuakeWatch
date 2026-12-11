# QuakeWatch

[![CI](https://github.com/laurence702/QuakeWatch/actions/workflows/ci.yml/badge.svg)](https://github.com/laurence702/QuakeWatch/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

A small earthquake pipeline over the public USGS feed. It saves the raw response, cleans it into Parquet, picks out events of magnitude 4.5 and above, and shows the day's activity on a Streamlit map.

It is a learning project: an open-source take on a Microsoft Fabric earthquake pipeline, written in plain Python and pandas. It is not a warning system. Alerts are printed to the console and no email is sent.

## Architecture

```mermaid
flowchart LR
  U[USGS all_day feed] --> I[ingest_data]
  I --> B[(Bronze: raw JSON)]
  B --> P[process_data]
  P --> S[(Silver: Parquet)]
  S --> A[analyze_and_alert]
  A --> G[(Gold: magnitude 4.5 and above)]
  A --> C[Console alert for subscribers within 300 km]
  S --> D[Streamlit dashboard]
  D -- subscribe form --> Q[(SQLite subscribers)]
  Q --> A
```

| Step | Code | What it does |
|---|---|---|
| Ingest | `src/ingest_data.py` | Fetches the past day of events and writes the response unchanged to `data/bronze/` |
| Process | `src/process_data.py` | Flattens each event into a Parquet row in `data/silver/`, then archives the JSON |
| Analyse | `src/analyze_and_alert.py` | Writes significant events to `data/gold/`, skips IDs already alerted, matches subscribers by haversine distance |
| Dashboard | `src/dashboard.py` | Map, magnitude filter, summary figures, table and subscribe form |

`run.sh` runs the three pipeline steps once, then starts the dashboard. Nothing schedules it.

## Run it locally

Needs Python 3.11.

```bash
python3.11 -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt
./run.sh
```

Then open http://localhost:8501.

With Docker:

```bash
docker build -t quakewatch .
docker run -p 8501:8501 quakewatch
```

## Tests

```bash
pip install -r requirements-dev.txt
make verify
```

The tests mock the USGS request and the geocoder, and use temporary directories and databases.

## Known limitations

- No scheduler. Each run fetches once.
- The dashboard reads only the newest Silver file and caches it, so restart it to see new data.
- Alerts are a mock that prints to the console. The SMTP settings in `src/utils/config.py` are not wired to it.
- The subscribe form has no email confirmation or unsubscribe. Do not expose it publicly as it stands.
- Subscribers live in a local SQLite file, which a container restart discards.
- The USGS request has no timeout or retry.
- Place names are geocoded through the public Nominatim service, which is rate limited.

A Databricks version is planned and not built.
