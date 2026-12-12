# GCP Cloud Storage & BigQuery Fundamentals

[![Open In Colab](https://colab.research.google.com/assets/colab-badge.svg)](https://colab.research.google.com/github/ananyaja/gcp-storage-bigquery-fundamentals-/blob/main/notebooks/gcs_to_bigquery_end_to_end.ipynb)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Google Cloud](https://img.shields.io/badge/Google%20Cloud-4285F4?logo=googlecloud&logoColor=white)](https://cloud.google.com/)
[![BigQuery](https://img.shields.io/badge/BigQuery-Standard%20SQL-669DF6?logo=googlebigquery&logoColor=white)](https://cloud.google.com/bigquery)

Modular **Google Cloud Storage (`gcloud storage`)** commands, **BigQuery CLI (`bq`)** scripts, and **BigQuery Standard SQL** patterns for deterministic data staging, cleaning, deduplication, and quarantine isolation—paired with a unified **Google Colab** notebook.

[![Open In Colab](https://colab.research.google.com/assets/colab-badge.svg)](https://colab.research.google.com/github/ananyaja/gcp-storage-bigquery-fundamentals-/blob/main/notebooks/gcs_to_bigquery_end_to_end.ipynb)

---

## Repository Structure

```text
gcp-storage-bigquery-fundamentals/
├── 01_gcloud_storage/
│   └── storage_commands.sh               # Bucket inspection, uploads, wildcards, rsync, metadata
├── 02_bigquery_cli/
│   └── bq_cli_commands.sh                # Dataset creation, schema checks, GCS loads, exports
├── 03_bigquery_sql/
│   ├── 01_ddl_and_staging.sql            # Raw STRING landing table & partitioned/clustered target
│   ├── 02_cleaning_and_dedup.sql         # Whitespace trimming, SAFE_CAST, QUALIFY deduplication
│   └── 03_quarantine_pattern.sql         # Isolating malformed records with audit reasons
├── notebooks/
│   └── gcs_to_bigquery_end_to_end.ipynb  # Unified Colab workflow combining CLI + BigQuery SQL
└── samples/
    └── orders_dirty.csv                  # Deliberately dirty test dataset (8 rows)

```

## Quick Start (Cloud Shell or Local Terminal)

### 1. Stage Sample Data in Cloud Storage

```shell
export PROJECT_ID="your-gcp-project-id"
export BUCKET="gs://${PROJECT_ID}-raw-landing"

./01_gcloud_storage/storage_commands.sh
```

### 2. Create Datasets & Load Raw CSV via `bq` CLI

```shell
./02_bigquery_cli/bq_cli_commands.sh
```

### 3. Run BigQuery SQL Curation & Quarantine Scripts

```shell
bq --location=asia-south1 query --use_legacy_sql=false < 03_bigquery_sql/01_ddl_and_staging.sql
bq --location=asia-south1 query --use_legacy_sql=false < 03_bigquery_sql/02_cleaning_and_dedup.sql
bq --location=asia-south1 query --use_legacy_sql=false < 03_bigquery_sql/03_quarantine_pattern.sql
```

## Sample Validation Results (`samples/orders_dirty.csv`)

| **Stage / Table** | **Row Count** | **Notes** |
| --- | --- | --- |
| `raw_staging.orders_fundamentals_raw` | **8** | Ingested as `STRING` so dirty rows never<br>fail load |
| `curated_data.orders_fundamentals_clean` | **3** | Trimmed (`ORD-1002`), deduplicated<br>(`ORD-1001` latest kept), partitioned by<br>`order_date` |
| `curated_data.orders_fundamentals_quarantine` | **4** | Captures `MISSING_ORDER_ID`,<br>`INVALID_ORDER_DATE`,<br>`NON_POSITIVE_AMOUNT`,<br>`NON_NUMERIC_AMOUNT` |

## License

Released under the [MIT License](LICENSE).