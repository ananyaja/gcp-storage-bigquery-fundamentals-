#!/usr/bin/env bash
set -euo pipefail

# Core BigQuery CLI (bq) commands for datasets, schema inspection, GCS loads, queries, and exports
PROJECT_ID="${PROJECT_ID:-industrial-gist-325210}"
LOCATION="${LOCATION:-asia-south1}"
RAW_DATASET="raw_staging"
CURATED_DATASET="curated_data"
RAW_TABLE="orders_fundamentals_raw"
BUCKET="${BUCKET:-gs://${PROJECT_ID}-raw-landing}"

# 1. Create datasets if they do not exist (-f makes mk idempotent)
bq --location="${LOCATION}" mk -f --dataset "${PROJECT_ID}:${RAW_DATASET}"
bq --location="${LOCATION}" mk -f --dataset "${PROJECT_ID}:${CURATED_DATASET}"

# 2. List datasets and inspect metadata
bq ls --project_id="${PROJECT_ID}"
bq show "${PROJECT_ID}:${RAW_DATASET}"

# 3. Load CSV from Cloud Storage into BigQuery as all-STRING staging table
# Loading raw landing tables as STRING prevents ingestion failures on dirty rows
bq --location="${LOCATION}" load \
  --source_format=CSV \
  --skip_leading_rows=1 \
  --replace \
  "${PROJECT_ID}:${RAW_DATASET}.${RAW_TABLE}" \
  "${BUCKET}/fundamentals/raw/orders_dirty.csv" \
  "order_id:STRING,customer_id:STRING,order_date:STRING,amount:STRING,status:STRING,updated_at:STRING"

# 4. Inspect table schema, row count, and preview rows
bq show "${PROJECT_ID}:${RAW_DATASET}.${RAW_TABLE}"
bq show --schema --format=prettyjson "${PROJECT_ID}:${RAW_DATASET}.${RAW_TABLE}"
bq head -n 10 "${PROJECT_ID}:${RAW_DATASET}.${RAW_TABLE}"

# 5. Run Standard SQL queries directly from the CLI
bq --location="${LOCATION}" query --use_legacy_sql=false \
  "SELECT COUNT(*) AS raw_row_count FROM \`${PROJECT_ID}.${RAW_DATASET}.${RAW_TABLE}\`"

# 6. Export curated table back to Cloud Storage as compressed CSV (uncomment after running SQL curation)
# bq --location="${LOCATION}" extract \
#   --destination_format=CSV \
#   --compression=GZIP \
#   "${PROJECT_ID}:${CURATED_DATASET}.orders_fundamentals_clean" \
#   "${BUCKET}/fundamentals/exports/orders_clean_*.csv.gz"
