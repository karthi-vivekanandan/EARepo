# P5 — Relational Databases → Managed Service First

**Disposition:** Replatform (usually paired with P1/P2/P4) · **From:** Self-managed
Oracle / DB2 / SQL Server on a VM · **To:** A managed database service — migrated to
PostgreSQL where feasible (license escape), otherwise a like-for-like managed edition.

## When to use this pattern

- Any application's database, migrated alongside its application (P1, P2, or P4) —
  this pattern is rarely executed standalone; it's the database half of another
  pattern's migration.
- The decision to escape to PostgreSQL vs. stay like-for-like hinges on one thing:
  **does the application use vendor-proprietary SQL/features that would require
  rewriting queries or stored procedures?** If yes and the volume is small, escape. If
  the codebase is saturated with vendor-specific PL/SQL, a like-for-like managed
  edition first (with PostgreSQL as a later modernization) is the pragmatic call — say
  so explicitly in the disposition record rather than silently defaulting to "keep it
  as is."

## Decision: escape to PostgreSQL, or like-for-like managed edition?

| Signal | Lean toward |
|---|---|
| Simple CRUD, standard SQL, few/no stored procedures | PostgreSQL escape |
| Heavy use of vendor-proprietary procedural SQL (PL/SQL, T-SQL-specific features) | Like-for-like managed edition first |
| Licensing cost is a major driver of the app's TCO (see gap M7 in the assumptions register) | PostgreSQL escape — this is the point of the license-escape principle |
| Vendor contract has years remaining and BYOL is viable | Like-for-like managed edition, revisit at contract renewal |

## Implementation steps

### 1. Assess portability before committing to an approach

```bash
# Find stored procedures / vendor-specific SQL that would need conversion
grep -rli "PL/SQL\|CREATE OR REPLACE PACKAGE\|DBMS_\." db/ | wc -l
grep -rn "TOP \|IDENTITY(" db/*.sql   # SQL Server-specific syntax
```

Tools like `pgloader` or a cloud provider's database migration assessment service can
produce a compatibility report automatically — use one before hand-estimating effort.

### 2. Externalize the connection string and credentials (regardless of target)

```java
// Before: hardcoded or app-server JNDI-resolved connection string
// After: environment-driven, matching the P1/P2 pattern
// application.yml
spring:
  datasource:
    url: jdbc:postgresql://${DATABASE_HOST}:5432/${DATABASE_NAME}
    username: ${DATABASE_USER}
    hikari:
      maximum-pool-size: 10
      connection-timeout: 3000
```

### 3a. PostgreSQL escape path — schema and data migration

```bash
# Schema conversion assessment (illustrative — use your cloud provider's
# database migration assessment tool for a real compatibility report)
pgloader --with "quote identifiers" \
  oracle://app_user:pass@legacy-db:1521/ORCLDB \
  postgresql://app_user:pass@new-db:5432/appdb
```

```sql
-- Common conversion: Oracle sequence + trigger -> PostgreSQL native identity column
-- Before (Oracle):
--   CREATE SEQUENCE customer_seq;
--   CREATE TRIGGER customer_bir BEFORE INSERT ON customer
--     FOR EACH ROW BEGIN :NEW.id := customer_seq.NEXTVAL; END;

-- After (PostgreSQL):
CREATE TABLE customer (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name TEXT NOT NULL
);
```

### 3b. Like-for-like managed edition path

```hcl
# Azure: SQL Managed Instance — closest like-for-like to on-prem SQL Server
resource "azurerm_mssql_managed_instance" "app_db" {
  name                = "sqlmi-appid-01234"
  resource_group_name = var.resource_group_name
  location            = var.location
  license_type        = "BasePrice"   # BYOL — see assumption A9 on license portability
  sku_name            = "GP_Gen5"
  vcores              = 4
  storage_size_in_gb  = 256

  administrator_login          = "sqladmin"
  administrator_login_password = null  # Guardrail G5: use Entra ID auth instead
}
```

### 4. Managed PostgreSQL provisioning (both clouds)

```hcl
# Azure
resource "azurerm_postgresql_flexible_server" "app_db" {
  name                = "psql-appid-01234"
  resource_group_name = var.resource_group_name
  location            = var.location
  sku_name            = "GP_Standard_D4s_v3"
  version             = "16"
  storage_mb          = 65536

  public_network_access_enabled = false   # guardrail G3
  authentication {
    active_directory_auth_enabled = true  # guardrail G5
    password_auth_enabled         = false
  }

  high_availability {
    mode = "ZoneRedundant"                # guardrail R5 for tier-1/tier-2 apps
  }
}
```

```hcl
# GCP
resource "google_sql_database_instance" "app_db" {
  name             = "psql-appid-01234"
  database_version = "POSTGRES_16"

  settings {
    tier              = "db-custom-4-16384"
    availability_type = "REGIONAL"          # guardrail R5

    ip_configuration {
      ipv4_enabled = false                 # guardrail G3
    }
    backup_configuration {
      enabled                        = true
      point_in_time_recovery_enabled = true
    }
  }

  deletion_protection = true
}
```

### 5. Cutover approach: replicate first, cut over on a scheduled window, keep rollback available

```bash
# Illustrative CDC-based cutover, not a one-shot dump/restore for anything tier-1
# 1. Initial bulk load
pg_dump --format=custom legacy_db | pg_restore -d new_db

# 2. Ongoing replication until cutover (e.g., via a CDC tool, or native logical replication)
# 3. Application config switch (env var change, not a code deploy) at the cutover window
# 4. Verify row counts / checksums before declaring done
```

## Guardrail checklist

- [ ] G3 — no public network access on the managed instance; encryption at rest and
      in transit
- [ ] G5 — federated/managed identity authentication, not a static admin password
      committed anywhere
- [ ] G8 — managed service chosen over a self-managed database on a VM, unless a
      documented exit note for a tier-1 service says otherwise
- [ ] R5 — resilience tier declared; high-availability/regional config matches it
- [ ] M7 (gap register) — license review completed and recorded before this migration
      proceeds, since license terms can invert the cost case

## Common pitfalls

- **Migrating the schema but not the operational habits.** A DBA team used to manual
  index tuning and manual failover needs the managed service's automated equivalents
  explained and trusted — don't let the team re-build a manual failover runbook next to
  a managed service's built-in one.
- **Sizing the managed instance to match the old VM** instead of right-sizing off
  actual utilization data from discovery. This is one of the most common ways a
  "managed service" migration fails to produce the expected savings.
- **Underestimating stored-procedure conversion effort** when escaping to PostgreSQL —
  run the portability assessment (step 1) before committing a wave date, not after.

## Related

- [`../pattern-catalog.md`](../pattern-catalog.md)
- [`p01-java-appserver-replatform.md`](p01-java-appserver-replatform.md) — this
  pattern is usually executed together with P1
- [`../../07-adoption-and-kpis/gaps-register.md`](../../07-adoption-and-kpis/gaps-register.md) — gap M7, licensing exposure
