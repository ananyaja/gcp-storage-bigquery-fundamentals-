-- 02_cleaning_and_dedup.sql
-- Trims whitespace, safely casts types, filters invalid records, and deduplicates via QUALIFY

CREATE OR REPLACE TABLE `industrial-gist-325210.curated_data.orders_fundamentals_clean`
PARTITION BY order_date
CLUSTER BY customer_id, status AS
WITH standardized AS (
  SELECT
    TRIM(order_id) AS order_id,
    TRIM(customer_id) AS customer_id,
    SAFE.PARSE_DATE('%Y-%m-%d', TRIM(order_date)) AS order_date,
    SAFE_CAST(TRIM(amount) AS NUMERIC) AS amount,
    UPPER(TRIM(status)) AS status,
    SAFE_CAST(TRIM(updated_at) AS TIMESTAMP) AS updated_at
  FROM `industrial-gist-325210.raw_staging.orders_fundamentals_raw`
)
SELECT
  order_id,
  customer_id,
  order_date,
  amount,
  status,
  updated_at
FROM standardized
WHERE order_id IS NOT NULL
  AND order_id != ''
  AND customer_id IS NOT NULL
  AND customer_id != ''
  AND order_date IS NOT NULL
  AND amount IS NOT NULL
  AND amount > 0
  AND updated_at IS NOT NULL
QUALIFY ROW_NUMBER() OVER (
  PARTITION BY order_id
  ORDER BY updated_at DESC
) = 1;
