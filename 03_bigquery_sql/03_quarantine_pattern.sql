-- 03_quarantine_pattern.sql
-- Captures every rejected row with an explicit failure reason and audit timestamp

CREATE OR REPLACE TABLE `industrial-gist-325210.curated_data.orders_fundamentals_quarantine` AS
WITH evaluated AS (
  SELECT
    order_id,
    customer_id,
    order_date,
    amount,
    status,
    updated_at,
    CASE
      WHEN order_id IS NULL OR TRIM(order_id) = '' THEN 'MISSING_ORDER_ID'
      WHEN customer_id IS NULL OR TRIM(customer_id) = '' THEN 'MISSING_CUSTOMER_ID'
      WHEN SAFE.PARSE_DATE('%Y-%m-%d', TRIM(order_date)) IS NULL THEN 'INVALID_ORDER_DATE'
      WHEN SAFE_CAST(TRIM(amount) AS NUMERIC) IS NULL THEN 'NON_NUMERIC_AMOUNT'
      WHEN SAFE_CAST(TRIM(amount) AS NUMERIC) <= 0 THEN 'NON_POSITIVE_AMOUNT'
      WHEN SAFE_CAST(TRIM(updated_at) AS TIMESTAMP) IS NULL THEN 'INVALID_UPDATED_AT'
      ELSE NULL
    END AS quarantine_reason,
    CURRENT_TIMESTAMP() AS quarantined_at
  FROM `industrial-gist-325210.raw_staging.orders_fundamentals_raw`
)
SELECT
  order_id,
  customer_id,
  order_date,
  amount,
  status,
  updated_at,
  quarantine_reason,
  quarantined_at
FROM evaluated
WHERE quarantine_reason IS NOT NULL;
