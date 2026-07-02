-- Example transformation logic applied when loading each source system
-- into the unified analytics schema. See docs/source_to_target_mapping.md
-- for the full field-level specification.

-- CRM System -> dim_customer
INSERT INTO dim_customer (customer_id, customer_name, signup_date, region_code)
SELECT
    LPAD(cust_id, 10, '0')            AS customer_id,
    INITCAP(TRIM(cust_name))          AS customer_name,
    TO_DATE(signup_dt, 'MM/DD/YYYY')  AS signup_date,
    region_cd                         AS region_code
FROM stg_crm_system;

-- Policy DB -> fact_policy
INSERT INTO fact_policy (policy_id, customer_id, premium_amount, status)
SELECT
    policy_no,
    cust_id,
    CAST(premium_amt AS NUMERIC(12,2)),
    CASE policy_status
        WHEN 'A' THEN 'ACTIVE'
        WHEN 'L' THEN 'LAPSED'
        WHEN 'C' THEN 'CANCELLED'
    END AS status
FROM stg_policy_db;

-- Claims Feed -> fact_claim
INSERT INTO fact_claim (claim_id, policy_id, claim_date, claim_amount)
SELECT
    claim_id,
    policy_no,
    CAST(claim_dt AS DATE),
    CAST(claim_amt AS NUMERIC(12,2))
FROM stg_claims_feed;
