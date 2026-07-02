-- Automated data quality gates, run on every pipeline load.
-- Any row returned here represents a failed check that blocks promotion
-- of that batch to the reporting layer.

-- 1. Null checks on required fields
SELECT 'dim_customer' AS table_name, 'customer_id' AS column_name, COUNT(*) AS violations
FROM dim_customer WHERE customer_id IS NULL
UNION ALL
SELECT 'fact_policy', 'premium_amount', COUNT(*)
FROM fact_policy WHERE premium_amount IS NULL;

-- 2. Duplicate checks on primary keys
SELECT 'fact_claim' AS table_name, claim_id, COUNT(*) AS duplicate_count
FROM fact_claim
GROUP BY claim_id
HAVING COUNT(*) > 1;

-- 3. Referential integrity: every claim must reference an existing policy
SELECT c.claim_id
FROM fact_claim c
LEFT JOIN fact_policy p ON c.policy_id = p.policy_id
WHERE p.policy_id IS NULL;

-- 4. Range validation: premiums and claim amounts must be non-negative
SELECT policy_id, premium_amount
FROM fact_policy
WHERE premium_amount <= 0;

SELECT claim_id, claim_amount
FROM fact_claim
WHERE claim_amount < 0;

-- 5. Freshness check: no source table should be more than 24h stale
SELECT table_name, last_loaded_at
FROM etl_load_log
WHERE last_loaded_at < NOW() - INTERVAL '24 hours';
