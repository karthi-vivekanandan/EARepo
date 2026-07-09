# P11 — File Shares, Backup, Archive → Cloud Object Storage with Lifecycle Tiering

**Disposition:** Replatform (often paired with a Retire or Retain-with-revisit
elsewhere in the estate) · **From:** Tape, NAS, on-prem file shares · **To:** Cloud
object storage with lifecycle tiering; immutable storage for records-retention data.

This pattern is also the mechanism behind the "retention before decommission" rule
(see
[`../../02-reference-models/placement-decision-model.md`](../../02-reference-models/placement-decision-model.md))
— nothing else in the catalog gets decommissioned until its retention obligations are
proven here first.

## When to use this pattern

- File shares, backup targets, or archives — not an application's active operational
  data store (that's P5).
- Any application being decommissioned (any disposition) that has records-retention or
  legal-hold obligations routes its historical data through this pattern **before**
  guardrail G10's decommission clock can be considered satisfied.

## Before / after

| | Before | After |
|---|---|---|
| Storage | NAS / tape, manual retention management | Object storage with automated lifecycle policies |
| Access frequency tiers | Manually moved between storage classes | Automated lifecycle rules by object age/access pattern |
| Immutability | Physical tape, or "please don't delete this" convention | Enforced immutability/retention-lock policy, technically unbypassable |
| Restore testing | Rarely tested until an actual incident | Scheduled, automated restore tests (required before source decommission) |

## Implementation steps

### 1. Classify what's actually being migrated before choosing lifecycle rules

```markdown
Classification (feeds the lifecycle policy in step 3):
- [ ] Active files (accessed regularly) -> Hot/Standard tier
- [ ] Infrequently accessed but not yet archival -> Cool/Nearline tier
- [ ] Long-term archive, rarely accessed -> Archive tier
- [ ] Records-retention / legal-hold data -> Immutable storage, retention-locked, regardless of access frequency
```

### 2. Provision object storage with the correct default access posture

```hcl
# Azure
resource "azurerm_storage_account" "archive" {
  name                     = "stappid33445archive"
  resource_group_name      = var.resource_group_name
  location                 = var.location
  account_tier             = "Standard"
  account_replication_type = "GRS"

  public_network_access_enabled = false   # guardrail G3
  min_tls_version                = "TLS1_2"
}

resource "azurerm_storage_container" "records" {
  name                  = "records-retention"
  storage_account_name  = azurerm_storage_account.archive.name
  container_access_type = "private"
}
```

```hcl
# GCP
resource "google_storage_bucket" "archive" {
  name                        = "appid-33445-archive"
  location                    = "US"
  storage_class                = "STANDARD"
  uniform_bucket_level_access  = true
  public_access_prevention     = "enforced"   # guardrail G3
}
```

### 3. Lifecycle rules — let the platform move data between tiers, don't script it manually

```hcl
# Azure — lifecycle management policy
resource "azurerm_storage_management_policy" "archive_lifecycle" {
  storage_account_id = azurerm_storage_account.archive.id

  rule {
    name    = "tier-by-age"
    enabled = true
    filters {
      blob_types = ["blockBlob"]
    }
    actions {
      base_blob {
        tier_to_cool_after_days_since_modification_greater_than    = 30
        tier_to_archive_after_days_since_modification_greater_than = 180
      }
    }
  }
}
```

```hcl
# GCP — lifecycle rule
resource "google_storage_bucket" "archive" {
  # ... (as above)
  lifecycle_rule {
    condition { age = 30 }
    action { type = "SetStorageClass", storage_class = "NEARLINE" }
  }
  lifecycle_rule {
    condition { age = 180 }
    action { type = "SetStorageClass", storage_class = "ARCHIVE" }
  }
}
```

### 4. Immutability / retention lock for records-retention data — this is what makes P11 satisfy guardrail G10 before decommission

```hcl
# Azure — immutability policy (WORM), time-based retention
resource "azurerm_storage_container_immutability_policy" "records_lock" {
  storage_container_resource_manager_id = azurerm_storage_container.records.resource_manager_id
  immutability_period_in_days           = 2555   # 7 years, per the records retention schedule
}
```

```hcl
# GCP — bucket retention lock
resource "google_storage_bucket" "records" {
  name     = "appid-33445-records-retention"
  location = "US"

  retention_policy {
    retention_period = 220752000   # 7 years in seconds
    is_locked         = true        # once locked, cannot be shortened or removed — confirm the period before locking
  }
}
```

### 5. Migration script — copy, verify checksums, then decommission the source

```bash
# Azure: AzCopy with checksum verification built in
azcopy copy "file:////nas-server/share/*" \
  "https://stappid33445archive.blob.core.windows.net/records-retention/" \
  --recursive --check-length

# GCP: gsutil rsync with checksum validation
gsutil -m rsync -r -c /mnt/nas-share gs://appid-33445-archive/
```

```python
# Post-migration validation — required before the source NAS/tape can be
# decommissioned under guardrail G10
import hashlib

def verify_migration(source_dir, bucket_client, prefix):
    mismatches = []
    for local_path, blob_name in enumerate_pairs(source_dir, prefix):
        local_hash = hashlib.sha256(open(local_path, "rb").read()).hexdigest()
        remote_hash = bucket_client.get_blob_checksum(blob_name)
        if local_hash != remote_hash:
            mismatches.append(blob_name)
    assert not mismatches, f"Checksum mismatch on {len(mismatches)} objects"
```

### 6. Restore test — prove it before the source is powered off

```bash
# Scheduled restore test (illustrative) — this evidence is what satisfies
# "retention before decommission" ahead of guardrail G10's decommission clock
gsutil cp gs://appid-33445-archive/sample-object.dat /tmp/restore-test/
sha256sum /tmp/restore-test/sample-object.dat   # compare against the recorded source checksum
```

```markdown
Restore test checklist (must pass before source decommission, guardrail G10):
- [ ] Random sample restored from each storage tier (hot, cool/nearline, archive)
- [ ] Checksums match recorded source checksums
- [ ] Restore time from archive tier measured against any regulatory retrieval-time expectation
- [ ] Test results attached to the disposition record as decommission evidence
```

## Guardrail checklist

- [ ] G3 — no public access on any archive/records bucket; encryption at rest
- [ ] G10 — restore test evidence attached and passed before the source system is
      powered off — this is the gate, not the migration itself
- [ ] R2 — data classification recorded; records-retention data locked at the
      classification-appropriate retention period
- [ ] BSA/AML and records-retention obligations (see the regulatory guardrail catalog)
      explicitly checked against the chosen retention period before locking it —
      locked retention policies cannot be shortened

## Common pitfalls

- **Locking a retention policy before confirming the retention period with
  compliance/legal.** Once locked (as in the GCP example above), the period generally
  cannot be shortened — get the period confirmed before applying `is_locked = true`.
- **Copying files without checksum verification.** A byte-for-byte transfer failure on
  a handful of files out of millions is easy to miss without automated verification —
  see step 5.
- **Treating "migrated" as "decommission-ready."** The restore test (step 6) is the
  actual gate for guardrail G10 — a successful copy is necessary but not sufficient.

## Related

- [`../pattern-catalog.md`](../pattern-catalog.md)
- [`../../03-standards-and-guardrails/guardrail-catalog-technology-cost.md`](../../03-standards-and-guardrails/guardrail-catalog-technology-cost.md) — G10
- [`../../02-reference-models/placement-decision-model.md`](../../02-reference-models/placement-decision-model.md) — "retention before decommission"
