# Pandas — Python ETL Tool Demo

**Course:** YZV 322E — Applied Data Engineering (Spring 2026)
**Student:** Yusuf Alper ILHAN — 150230318
**Topic:** End-to-end ETL (Extract – Transform – Load) pipeline with Pandas
**Category:** Python ETL (Weeks 9–10–11–12)

---

## 1. What Is This Tool?

[Pandas](https://pandas.pydata.org/) is an open-source, BSD-licensed Python library
that provides high-performance, easy-to-use data structures (`Series`, `DataFrame`)
and data analysis tools. With a single, consistent API it covers all three stages of
an ETL pipeline — **Extract**, **Transform** and **Load** — which makes it the de-facto
Python tool for in-memory data wrangling. This repository demonstrates Pandas on a
realistic, low-quality e-commerce dataset and runs the entire pipeline live inside a
single Jupyter notebook.

---

## 2. Prerequisites

| Component | Recommended version | Why |
|---|---|---|
| Operating system | macOS / Linux / Windows (WSL2) | Required by Docker |
| Docker Engine | 24.0 or newer | To build and run the container |
| Docker Compose | v2 (bundled with Docker Desktop) | For the `docker compose` CLI |
| Free RAM | At least 2 GB | For the container + JupyterLab |
| Free disk space | At least 2 GB | Image layers + output files |
| Browser | Modern Chrome / Firefox / Safari | JupyterLab UI |
| Free port | 8888 | JupyterLab access |

> A local Python install is **not** required. All dependencies are baked into the
> Docker image. If you do prefer to run without Docker, Python 3.11+ is sufficient.

Pinned package versions (`requirements.txt`):

```
pandas==2.2.3
numpy==2.2.1
pyarrow==18.1.0
jupyterlab==4.3.4
notebook==7.3.2
ipywidgets==8.1.5
```

---

## 3. Installation

### 3.1 Clone the repository

```bash
git clone https://github.com/YusufAlper17/pandas_tool_project.git
cd pandas_tool_project
```

### 3.2 Build the Docker image and start the container

```bash
docker compose up -d --build
```

This single command:

1. Builds the image `pandas-etl-demo:latest` from the `Dockerfile`.
2. Starts the container in detached mode (`-d`).
3. Mounts the `data/`, `notebooks/` and `output/` folders as volumes,
   so any change you make on the host is visible inside the container immediately.
4. Maps container port `8888` to host port `8888`.

### 3.3 Verify that the container is running

```bash
docker ps
```

You should see a container called `pandas-etl-demo` in `Up` state.

### 3.4 Optional: run without Docker

```bash
python -m venv .venv
source .venv/bin/activate          # Windows: .venv\Scripts\activate
pip install -r requirements.txt
jupyter lab --notebook-dir=.
```

---

## 4. Running the Example

### 4.1 Open JupyterLab

Open this URL in your browser:

```
http://localhost:8888/?token=pandas-etl-demo
```

**Will this work on every PC?** Yes — as long as Docker is running and the container
is started with the port mapping `8888:8888`, `localhost:8888` will work on that
machine. `localhost` always means “this computer”.

If port **8888** is already in use, change the host port in `docker-compose.yml`,
for example:

```yaml
ports:
  - "8889:8888"
```

Then the URL becomes:

```
http://localhost:8889/?token=pandas-etl-demo
```

> The token (`pandas-etl-demo`) is pinned in both `Dockerfile` and `docker-compose.yml`.
> Change it freely if you want a different one.

### 4.2 Open the notebook

In the JupyterLab file browser on the left, double-click:

```
notebooks/pandas_etl_demo.ipynb
```

### 4.3 Run all cells

From the top menu:

```
Run → Run All Cells
```

…or step through manually with `Shift + Enter`.

### 4.4 Dataset note

This project assumes you already have the dataset files under `data/` and the
notebook reads them directly (no dataset generator script is required).

### 4.5 Stop the container when done

```bash
docker compose down
```

---

## 5. Expected Output

The project is reproducible end-to-end: running `docker compose up -d --build`
and opening the notebook produces the same files and the same KPI numbers on
any machine. The screenshots below were captured on the author's laptop and
are stored under `docs/screenshots/`.

### 5.1 Docker build & container startup

Running `docker compose up -d --build` from the project root:

![Terminal — docker compose up -d --build](docs/screenshots/terminal-docker-compose-up.png)

What to verify in this screen:

- All 15 build steps finish with `FINISHED` (no red `ERROR` lines).
- The image is tagged `docker.io/library/pandas-etl-demo:latest`.
- The last two lines show `Image pandas-etl-demo:latest Built` and
  `Container pandas-etl-demo Recreated`, meaning the container is up.

You can cross-check with:

```bash
docker ps
```

```
CONTAINER ID   IMAGE                     COMMAND                  STATUS         PORTS                    NAMES
xxxxxxxxxxxx   pandas-etl-demo:latest    "jupyter lab --ip=0…"    Up X seconds   0.0.0.0:8888->8888/tcp   pandas-etl-demo
```

### 5.2 JupyterLab workspace

Open <http://localhost:8888/?token=pandas-etl-demo> in a browser. The launcher
loads with the mounted project tree on the left:

![JupyterLab launcher and file browser](docs/screenshots/jupyterlab-home.png)

What to verify in this screen:

- The left file browser shows `data/`, `notebooks/`, `output/` and
  `requirements.txt` — i.e. the host volumes are mounted correctly.
- The launcher exposes a **Python 3 (ipykernel)** kernel, so the Pandas
  environment is alive.
- Next step: double-click `notebooks/` → `pandas_etl_demo.ipynb`.

### 5.3 Notebook — Load stage after Run All

From the top menu choose **Run → Run All Cells** and scroll to the bottom. The
final **L — Load** section writes CSV + Parquet files and prints a size
comparison:

![Notebook — L.1, L.2 and L.3 output](docs/screenshots/notebook-etl-complete.png)

What to verify in this screen:

- **L.1 (CSV):** `orders_enriched.csv: 515.8 KB` and `monthly_revenue.csv: 0.8 KB`.
- **L.2 (Parquet):** `orders_enriched.parquet: 134.6 KB` — `pyarrow` is used
  under the hood by `DataFrame.to_parquet()`.
- **L.3 (comparison):** the size table shows Parquet is `0.26x` the size of CSV
  on this dataset — i.e. ~74% smaller for the same rows.

### 5.4 Other key textual outputs

Throughout the notebook, a few cells print text that the screenshots above do
not capture. These are useful as sanity checks:

**Environment check:**
```
Pandas: 2.2.3   |   NumPy: 2.2.1
```

**Raw table sizes:**
```
           table  rows  columns
0     orders_raw  2025       12
1  customers_raw   358        9
2   products_raw    60        7
```

**Standardized payment methods (16 → 5):**
```
['BankTransfer', 'CashOnDelivery', 'CreditCard', 'DebitCard', 'PayPal']
```

**Monthly revenue KPI (sample rows):**
```
                        orders  customers    revenue  avg_basket
order_year order_month
2024       7                95         80 726,677.84    7,649.24
           8                80         67 494,441.47    6,180.52
           9                90         78 296,543.93    3,294.93
```

### 5.5 Files produced by the pipeline

After a successful run, the `output/` folder contains:

| File | Description | Approx. size |
|---|---|---|
| `orders_enriched.csv` | Cleaned + enriched order table (CSV) | ~516 KB |
| `orders_enriched.parquet` | Same table, compressed columnar format | ~135 KB |
| `monthly_revenue.csv` | Monthly revenue KPI table | ~1 KB |

These three files are the deliverables of the pipeline. `orders_enriched.*` is
the analytics-ready fact table and `monthly_revenue.csv` is the KPI table
consumed by downstream dashboards or warehouses.

---

## 6. Repository Structure

```
pandas_tool_project/
├── Dockerfile                 # Python 3.11 slim + Pandas + JupyterLab image
├── docker-compose.yml         # Single-service orchestration
├── requirements.txt           # Pinned Python dependencies
├── .dockerignore              # Build-context exclusions (not copied into image)
├── .gitignore                 # Git exclusions
├── README.md                  # This file
├── docs/
│   └── screenshots/           # README screenshots (PNG)
├── data/                      # Raw CSV input files (Extract source)
│   ├── orders_raw.csv
│   ├── customers_raw.csv
│   └── products_raw.csv
├── notebooks/
│   └── pandas_etl_demo.ipynb  # End-to-end live ETL demo
├── output/                    # Pipeline output (Load target)
│   ├── orders_enriched.csv
│   ├── orders_enriched.parquet
│   └── monthly_revenue.csv
```

---

## 7. ETL Pipeline Summary

| Stage | What happens | Pandas API used |
|---|---|---|
| **E — Extract** | Read 3 raw CSV files, profile them, surface quality issues | `read_csv`, `info`, `head`, `describe`, `isna`, `value_counts` |
| **T — Transform** | Clean text, standardize categories, cast types, handle outliers, fill missing values, join, aggregate | `str.strip`, `replace`, `map`, `to_numeric`, `to_datetime`, `clip`, `fillna`, `dropna`, `drop_duplicates`, `assign`, `merge`, `groupby`, `agg` |
| **L — Load** | Persist the cleaned data as CSV and Parquet | `to_csv`, `to_parquet` |

---

## 8. Course Connection

This tool maps directly to the **Python ETL block (Weeks 9–10–11–12)** of the course.
Pandas is the typical engine of the *Transform* stage inside larger orchestration
tools — for example, the body of an Airflow `PythonOperator` or a NiFi
`ExecuteScript` processor. The pipeline shown here can be dropped into either of
those without any change in the data-manipulation code.

The closest alternative to Pandas today is **Polars**:

- **Pandas** — eager execution, single-threaded, ideal for small/medium data, huge
  ecosystem.
- **Polars** — lazy execution, multi-threaded (Rust), much faster on large data,
  ecosystem still growing.

---

## 9. Troubleshooting

| Symptom | Fix |
|---|---|
| `Port 8888 already in use` | Run `docker compose down`, or change the port mapping in `docker-compose.yml` to `"8889:8888"`. |
| Browser asks for a token | Use the URL `http://localhost:8888/?token=pandas-etl-demo`. |
| Notebook still shows old outputs | `Kernel → Restart Kernel and Clear Outputs`, then `Run All Cells`. |
| Dependency error during build | `docker compose build --no-cache` for a clean rebuild. |
| Cannot write to `output/` | Make sure the host folder is writable: `chmod -R u+rw output/`. |

---

## 10. AI Usage Disclosure

These are the AI tools I used while putting this project together. Every
suggestion was reviewed, run and adjusted by me before it made it into the
final version.

| Tool | Purpose |
|---|---|
| **Cursor (Claude backend)** | Drafting the README, writing the markdown explanations inside the notebook, and suggesting small refactors while I was editing the code. |
| **Gemini** | Brainstorming the overall structure of the ETL demo, sketching the presentation script, and double-checking the trickier Pandas steps. |

---

## 11. License

- Pandas: **BSD 3-Clause License** (the original library).
- This repository: shared for educational purposes under MIT-compatible terms.

## 12. References

- Pandas official documentation — <https://pandas.pydata.org/>
- Pandas API reference — <https://pandas.pydata.org/docs/reference/index.html>
- Polars (comparison) — <https://pola.rs/>
- Apache Parquet — <https://parquet.apache.org/>
- PyArrow — <https://arrow.apache.org/docs/python/>
