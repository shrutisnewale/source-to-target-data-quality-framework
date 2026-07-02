# Source-to-Target Mapping Specification

Documents how fields from each of the five upstream source systems map into the
unified analytics schema, including transformation rules and validation checks
applied at load time.

## CRM System → `dim_customer`

| Source field | Target field | Transformation | Validation |
|---|---|---|---|
| `cust_id` | `customer_id` | Zero-padded to 10 chars | NOT NULL, unique |
| `cust_name` | `customer_name` | Trim, title-case | NOT NULL |
| `signup_dt` | `signup_date` | Cast `MM/DD/YYYY` → `DATE` | Must be ≤ current date |
| `region_cd` | `region_code` | Map to standard region enum | Must exist in `dim_region` |

## Policy DB → `fact_policy`

| Source field | Target field | Transformation | Validation |
|---|---|---|---|
| `policy_no` | `policy_id` | Direct copy | NOT NULL, unique |
| `cust_id` | `customer_id` | Direct copy | Must exist in `dim_customer` |
| `premium_amt` | `premium_amount` | Cast to `NUMERIC(12,2)` | Must be > 0 |
| `policy_status` | `status` | Map codes → `ACTIVE/LAPSED/CANCELLED` | Must be valid enum value |

## Claims Feed → `fact_claim`

| Source field | Target field | Transformation | Validation |
|---|---|---|---|
| `claim_id` | `claim_id` | Direct copy | NOT NULL, unique |
| `policy_no` | `policy_id` | Direct copy | Must exist in `fact_policy` |
| `claim_dt` | `claim_date` | Cast ISO-8601 → `DATE` | Must be ≥ policy start date |
| `claim_amt` | `claim_amount` | Cast to `NUMERIC(12,2)` | Must be ≥ 0 |

## Billing API → `fact_billing`

| Source field | Target field | Transformation | Validation |
|---|---|---|---|
| `invoice_id` | `invoice_id` | Direct copy | NOT NULL, unique |
| `cust_id` | `customer_id` | Direct copy | Must exist in `dim_customer` |
| `amount_due` | `amount_due` | Cast to `NUMERIC(12,2)` | Must be ≥ 0 |
| `due_dt` | `due_date` | Cast Unix epoch → `DATE` | Must be after invoice date |

## Legacy DW → `dim_customer` (backfill)

| Source field | Target field | Transformation | Validation |
|---|---|---|---|
| `LEGACY_ID` | `customer_id` | Cross-referenced via `dim_customer_xref` | Must resolve to a valid `customer_id` |
| `LEGACY_NAME` | `customer_name` | Trim, title-case, deduplicated against CRM | NOT NULL |

---

Every mapping above has a corresponding automated check in
[`sql/02_data_quality_checks.sql`](../sql/02_data_quality_checks.sql), run on
every pipeline load rather than after the fact.
