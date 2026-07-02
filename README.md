# Source-to-Target Mapping & Data Quality Framework

![SQL](https://img.shields.io/badge/SQL-advanced-00e0e0?style=flat-square)
![ETL](https://img.shields.io/badge/ETL-pipeline-informational?style=flat-square)
![Python](https://img.shields.io/badge/Python-validation-3776AB?style=flat-square&logo=python&logoColor=white)
![License](https://img.shields.io/badge/license-MIT-informational?style=flat-square)

> **"How do we know pipeline data is clean before it reaches a dashboard?"**

A data-engineering case study built at **EXL Services**: source-to-target mapping documentation and an automated SQL data-quality framework across five insurance source systems, feeding downstream reporting.

## Business context

Reporting teams were finding data issues *after* dashboards shipped — mismatched types, silent nulls, and duplicate records traced back to five different upstream systems (CRM, policy database, claims feed, billing API, legacy data warehouse). The fix needed to happen at the pipeline layer, not the dashboard layer.

## Approach

1. **Source-to-target mapping** — documented every field's origin, transformation rule, target schema, and validation rule across all five source systems. See [`docs/source_to_target_mapping.md`](docs/source_to_target_mapping.md).
2. **Automated SQL quality gates** — null checks, duplicate checks, referential integrity, and range validation embedded directly in the pipeline (not run manually after the fact). See [`sql/02_data_quality_checks.sql`](sql/02_data_quality_checks.sql).
3. **Scoring & monitoring** — a per-source data quality score, tracked before and after the quality gates went live.

## Key findings

![Data quality score by source system](assets/data_quality_before_after.png)

| Source system | Before | After |
|---|---|---|
| CRM System | 88.0% | 99.0% |
| Policy DB | 91.0% | 99.5% |
| Claims Feed | 84.0% | 98.8% |
| Billing API | 93.0% | 99.2% |
| Legacy DW | 79.0% | 98.4% |

- **Overall accuracy improved from a 91.4% baseline to 99.2%** after the quality gates were embedded in the pipeline.
- Quality gates run automatically on every load — reconciliation that previously took analysts hours of manual spot-checking now surfaces failures immediately, before data reaches any dashboard.

## Tech stack

`Advanced SQL` · `ETL` · `Python` (validation scripting)

## Repository structure

```
├── docs/source_to_target_mapping.md   field-level mapping spec across 5 source systems
├── sql/
│   ├── 01_source_to_target_examples.sql
│   ├── 02_data_quality_checks.sql
│   └── 03_quality_score_by_source.sql
├── assets/                            generated chart image
└── scripts/generate_chart.py
```

> **Note on data:** this repo documents the mapping specification and validation logic used in production. It does not include EXL Services' actual source data or connection details, which are confidential.

## Reproducing the chart

```bash
python3 -m venv venv && source venv/bin/activate
pip install -r requirements.txt
python scripts/generate_chart.py
```

## Author

**Shruti Newale** — Data Analytics · HR Operations
[LinkedIn](https://www.linkedin.com/in/shruti-n-147a28407/) · [Portfolio](https://github.com/shrutisnewale)

## License

[MIT](LICENSE)
