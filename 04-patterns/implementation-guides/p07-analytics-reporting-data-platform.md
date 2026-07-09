# P7 — Analytics, Reporting, Risk & Finance Data → Cloud Data Platform

**Disposition:** Refactor / Re-architect · **From:** On-prem data warehouse
appliances, reports querying operational databases directly · **To:** Re-architected
onto the cloud data platform (BigQuery/Dataflow/Vertex AI as the default analytical
spine — see
[`../../02-reference-models/placement-decision-model.md`](../../02-reference-models/placement-decision-model.md)),
retiring the on-prem warehouse appliance.

## When to use this pattern

- The workload is analytics, regulatory/finance reporting, or a data warehouse
  appliance — not an operational, transactional application (that's P1/P2/P5).
- This is also the pattern behind "data liberation" in hollowing the core banking
  platform (see
  [`../../03-standards-and-guardrails/disposition-framework.md`](../../03-standards-and-guardrails/disposition-framework.md)).

## Before / after

| | Before | After |
|---|---|---|
| Warehouse | On-prem appliance, fixed capacity, batch ETL windows | Cloud data warehouse, elastic, decoupled storage/compute |
| Data movement | Nightly batch ETL scripts, direct DB-to-DB links | Change-data-capture streaming; governed data products |
| Access pattern | Reports query operational databases directly | Reports query the analytical platform; operational databases are never queried directly by reporting tools |
| Schema evolution | Manual DBA-managed appliance schema | Managed platform, schema-as-code, quality SLOs published per dataset |

## Implementation steps

### 1. Stop reports from querying operational databases directly — this is the first guardrail, not an afterthought

```sql
-- Anti-pattern found during discovery: a nightly report hitting the OLTP database directly
-- SELECT * FROM production.transactions WHERE txn_date = CURRENT_DATE - 1;
-- This is exactly the "ad-hoc extract" the placement model blocks (principle AP10).
```

Replace with change-data-capture into the analytical platform, and point every report
at the analytical copy, never the operational source.

### 2. Set up change-data-capture from the operational database

```hcl
# GCP: Datastream CDC from the operational Cloud SQL / on-prem DB into BigQuery
resource "google_datastream_stream" "txn_cdc" {
  stream_id     = "txn-cdc-stream"
  location      = "us-central1"
  display_name  = "Transactions CDC to BigQuery"

  source_config {
    source_connection_profile = google_datastream_connection_profile.oltp_source.id
    postgresql_source_config {
      include_objects {
        postgresql_schemas {
          schema = "public"
          postgresql_tables { table = "transactions" }
        }
      }
    }
  }

  destination_config {
    destination_connection_profile = google_datastream_connection_profile.bq_dest.id
    bigquery_destination_config {
      source_hierarchy_datasets {
        dataset_template {
          location = "US"
        }
      }
    }
  }
}
```

### 3. Model the analytical schema as code, not as ad-hoc SQL run by a DBA

```sql
-- dbt model: models/finance/txn_daily_summary.sql
{{ config(materialized='table', partition_by={'field': 'txn_date', 'data_type': 'date'}) }}

SELECT
    txn_date,
    business_unit,
    SUM(amount) AS total_amount,
    COUNT(*) AS txn_count
FROM {{ source('raw_cdc', 'transactions') }}
GROUP BY txn_date, business_unit
```

```yaml
# models/finance/schema.yml — quality SLOs published alongside the model,
# not tribal knowledge held by one analyst
models:
  - name: txn_daily_summary
    columns:
      - name: txn_date
        tests: [not_null]
      - name: total_amount
        tests:
          - not_null
          - dbt_utils.accepted_range: { min_value: 0 }
```

### 4. Retire the point-to-point report query once the platform version is validated

```python
# Before: report tool connects directly to the OLTP database (blocked going forward)
# conn = psycopg2.connect(host="oltp-prod-db", ...)

# After: report queries the governed analytical dataset only
from google.cloud import bigquery
client = bigquery.Client()
query = """
    SELECT * FROM `project.finance.txn_daily_summary`
    WHERE txn_date = CURRENT_DATE() - 1
"""
rows = client.query(query).result()
```

### 5. Publish the dataset as a governed data product (not just "a table that exists")

```yaml
# data-catalog/txn_daily_summary.yaml — the artifact required by AP10
dataset: finance.txn_daily_summary
owner: finance-data-team@example.com
system_of_record: false          # this is a derived analytical dataset, not the golden source
golden_source: oltp-prod.transactions
data_classification: internal
quality_slo: "99% of daily partitions land by 06:00 UTC"
lineage: "CDC from oltp-prod.transactions -> dbt model txn_daily_summary"
```

### 6. Retire the on-prem warehouse appliance once reports are validated against the new platform

```markdown
Decommission checklist (feeds guardrail G10/G12):
- [ ] All reports repointed to the cloud analytical platform
- [ ] Parallel-run validation: 2 full reporting cycles matched within tolerance
- [ ] Records retention for historical warehouse data proven on the new platform
- [ ] Appliance powered off within 60 days of cutover
```

## Guardrail checklist

- [ ] AP10 / R2 — no direct reporting queries against operational databases; data
      classification recorded on every published dataset
- [ ] G9 — analytical platform is the one designated cloud (see placement model);
      operational data stays with its owning application
- [ ] G12 — appliance decommission evidence required before this migration's savings
      are recognized
- [ ] Data domain has a named owner and a declared golden source (never forked — see
      [`../../02-reference-models/placement-decision-model.md`](../../02-reference-models/placement-decision-model.md))

## Common pitfalls

- **Migrating the appliance's SQL 1:1 instead of re-modeling.** Warehouse appliance
  SQL is often written around that appliance's specific optimizer quirks; porting it
  unchanged into BigQuery/Snowflake-style engines frequently performs poorly until
  re-modeled around partitioning and clustering keys that make sense for the new
  engine.
- **Leaving the old direct-query path open "during transition."** Every day the
  direct-to-OLTP report path stays available is a day someone quietly starts
  depending on it again — cut it over on a scheduled date, not "whenever it's
  comfortable."
- **Not publishing the quality SLO and lineage until an incident forces the question.**
  Do this at model-build time, not after an auditor or downstream consumer asks "where
  did this number come from."

## Related

- [`../pattern-catalog.md`](../pattern-catalog.md)
- [`../../02-reference-models/placement-decision-model.md`](../../02-reference-models/placement-decision-model.md) — data architecture across two clouds
- [`../../03-standards-and-guardrails/disposition-framework.md`](../../03-standards-and-guardrails/disposition-framework.md) — "hollow the core," data liberation
