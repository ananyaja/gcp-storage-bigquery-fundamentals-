-- 01_ddl_and_staging.sql
-- Creates raw staging and curated schemas with partitioning and clustering

CREATE SCHEMA IF NOT EXISTS `industrial-gist-325210.raw_staging`
OPTIONS (location = 'asia-south1');

CREATE SCHEMA IF NOT EXISTS `industrial-gist-325210.curated_data`
OPTIONS (location = 'asia-south1');

-- Raw landing table: all STRING columns so dirty CSV rows never fail ingestion
CREATE TABLE IF NOT EXISTS `industrial-gist-325210.raw_staging.orders_fundamentals_raw` (
  order_id STRING,
  customer_id STRING,
  order_date STRING,
  amount STRING,
  status STRING,
  updated_at STRING
);

-- Curated target table: strongly typed, partitioned by order_date, clustered by customer_id & status
CREATE TABLE IF NOT EXISTS `industrial-gist-325210.curated_data.orders_fundamentals_clean` (
  order_id STRING NOT NULL,
  customer_id STRING NOT NULL,
  order_date DATE NOT NULL,
  amount NUMERIC NOT NULL,
  status STRING NOT NULL,
  updated_at TIMESTAMP NOT NULL
)
PARTITION BY order_date
CLUSTER BY customer_id, status;
