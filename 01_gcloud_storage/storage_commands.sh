#!/usr/bin/env bash
set -euo pipefail

# Core gcloud storage commands for staging, inspecting, syncing, and cleaning data
PROJECT_ID="${PROJECT_ID:-industrial-gist-325210}"
REGION="${REGION:-asia-south1}"
BUCKET="${BUCKET:-gs://${PROJECT_ID}-raw-landing}"

echo "Using Project: ${PROJECT_ID} | Bucket: ${BUCKET}"
gcloud config set project "${PROJECT_ID}"

# 1. Bucket inspection & creation (uncomment create if provisioning a new bucket)
# gcloud storage buckets create "${BUCKET}" --location="${REGION}" --uniform-bucket-level-access
gcloud storage buckets describe "${BUCKET}"

# 2. Upload local sample file and wildcard batches
gcloud storage cp samples/orders_dirty.csv "${BUCKET}/fundamentals/raw/orders_dirty.csv"
gcloud storage cp "samples/*.csv" "${BUCKET}/fundamentals/raw/batch/"

# 3. List objects recursively and inspect object metadata
gcloud storage ls -r "${BUCKET}/fundamentals/"
gcloud storage objects describe "${BUCKET}/fundamentals/raw/orders_dirty.csv"
gcloud storage du -s "${BUCKET}/fundamentals/"

# 4. Copy/move objects inside GCS (server-side transfer)
gcloud storage cp "${BUCKET}/fundamentals/raw/orders_dirty.csv" "${BUCKET}/fundamentals/archive/orders_dirty_backup.csv"

# 5. Sync a local directory with a GCS prefix
mkdir -p tmp/local_sync
cp samples/orders_dirty.csv tmp/local_sync/
gcloud storage rsync tmp/local_sync "${BUCKET}/fundamentals/synced/"

# 6. Download from GCS to local temporary directory
mkdir -p local_backup
gcloud storage cp "${BUCKET}/fundamentals/raw/orders_dirty.csv" local_backup/

# 7. Cleanup temporary objects (uncomment when ready to purge test prefixes)
# gcloud storage rm -r "${BUCKET}/fundamentals/synced/"
# gcloud storage rm "${BUCKET}/fundamentals/archive/orders_dirty_backup.csv"
