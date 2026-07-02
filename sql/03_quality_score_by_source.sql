-- Computes a per-source data quality score: the % of rows in the most
-- recent load batch that passed every applicable check in
-- 02_data_quality_checks.sql.

SELECT
    source_system,
    load_batch_id,
    ROUND(
        COUNT(*) FILTER (WHERE passed_all_checks)::NUMERIC
            / NULLIF(COUNT(*), 0) * 100,
        1
    ) AS quality_score_pct
FROM etl_row_validation_results
WHERE load_batch_id = (SELECT MAX(load_batch_id) FROM etl_row_validation_results)
GROUP BY source_system, load_batch_id
ORDER BY quality_score_pct;
