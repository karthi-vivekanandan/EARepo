# P8 — Vendor COTS with SaaS Edition → Repurchase

**Disposition:** Repurchase · **From:** A vendor COTS product running on-prem (or its
own VMs) · **To:** The vendor's SaaS edition, after third-party risk assessment and
data migration.

This pattern has the least application code to write and the most integration
plumbing — SSO, provisioning, data migration, and API integration replace
infrastructure work. Development teams often underestimate it because "we're not
building anything," when in practice the integration surface is comparable to a
custom build.

## When to use this pattern

- A mature SaaS edition of the current vendor product exists and covers the required
  capability.
- Data classification and third-party risk assessment (TPRM) permit it — this is a
  gate, not a formality (guardrail R4).
- Default choice for commodity capabilities: HR, CRM, service desk, collaboration,
  marketing.

## Implementation steps

### 1. TPRM gate first — don't start integration work before this clears

```markdown
Guardrail R4 checklist (ARB-lite gate on Repurchase disposition):
- [ ] Vendor SOC 2 Type II / ISO 27001 report reviewed
- [ ] Data residency confirmed (region allowlist — guardrail R1)
- [ ] Data classification of what will live in the SaaS product recorded (R2)
- [ ] Contract provisions: audit rights, incident notification SLA, subcontracting disclosure, termination assistance (R3)
- [ ] Criticality tier assigned — determines ongoing monitoring cadence
```

Do not start building SSO/provisioning integration until this checklist is signed off
— rework after the fact (e.g., discovering a data residency problem after data has
already been migrated) is expensive and sometimes not fully reversible.

### 2. Federated SSO — never a local account in the SaaS product (guardrail G5)

```xml
<!-- SAML SSO configuration (illustrative) — Entra ID as IdP -->
<EntityDescriptor entityID="https://vendor-saas.example.com/saml/metadata">
  <SPSSODescriptor AuthnRequestsSigned="true" WantAssertionsSigned="true"
                    protocolSupportEnumeration="urn:oasis:names:tc:SAML:2.0:protocol">
    <AssertionConsumerService index="0"
      Binding="urn:oasis:names:tc:SAML:2.0:bindings:HTTP-POST"
      Location="https://vendor-saas.example.com/saml/acs"/>
  </SPSSODescriptor>
</EntityDescriptor>
```

```bash
# Register the SaaS app as an Entra ID enterprise application (illustrative CLI)
az ad sp create-for-rbac --name "vendor-saas-app" --role Reader
```

### 3. Automated provisioning/deprovisioning via SCIM — not a manual user-add process

```json
// SCIM user resource pushed by the identity provider on hire/role-change/termination
{
  "schemas": ["urn:ietf:params:scim:schemas:core:2.0:User"],
  "userName": "jane.doe@example.com",
  "active": true,
  "groups": [{ "value": "finance-users", "display": "Finance Users" }]
}
```

```bash
# Test the SCIM endpoint before go-live — a broken deprovisioning path is a
# security finding waiting to happen (terminated employees retaining SaaS access)
curl -X PATCH "https://vendor-saas.example.com/scim/v2/Users/{id}" \
  -H "Authorization: Bearer $SCIM_TOKEN" \
  -H "Content-Type: application/scim+json" \
  -d '{"schemas":["urn:ietf:params:scim:api:messages:2.0:PatchOp"],"Operations":[{"op":"replace","path":"active","value":false}]}'
```

### 4. Data migration — export, transform, validate, then cut over

```python
# Illustrative export/import — the vendor's migration API/tool is usually the
# real mechanism; this shows the shape of the validation step teams skip
import csv

def export_legacy_records(source_conn):
    cursor = source_conn.cursor()
    cursor.execute("SELECT id, name, status, created_at FROM legacy_records")
    return cursor.fetchall()

def validate_migration(source_count, target_count, sample_checksums):
    assert source_count == target_count, f"Record count mismatch: {source_count} vs {target_count}"
    for record_id, expected_checksum in sample_checksums.items():
        actual = fetch_target_checksum(record_id)
        assert actual == expected_checksum, f"Checksum mismatch on {record_id}"
```

```markdown
Migration validation checklist:
- [ ] Record counts match source vs. target
- [ ] Sample of records (not just row counts) verified field-by-field
- [ ] Referential integrity checked (e.g., no orphaned child records)
- [ ] Legacy system kept read-only (not deleted) until validation and a bake period pass
```

### 5. Integrate the SaaS product's API for any remaining system-to-system needs

```java
// Example: calling the SaaS product's REST API from a service that still
// needs to read/write into it programmatically, using an OAuth client-credentials flow
@Service
public class VendorSaasClient {
    private final WebClient webClient;

    public Optional<CaseRecord> getCase(String caseId) {
        return webClient.get()
            .uri("/api/v2/cases/{id}", caseId)
            .header("Authorization", "Bearer " + tokenProvider.getAccessToken())
            .retrieve()
            .bodyToMono(CaseRecord.class)
            .blockOptional();
    }
}
```

```yaml
# Rate-limit and retry configuration — SaaS APIs enforce their own throttling;
# design for it rather than discovering it in production
resilience4j:
  ratelimiter:
    instances:
      vendorSaas:
        limitForPeriod: 50
        limitRefreshPeriod: 1s
  retry:
    instances:
      vendorSaas:
        maxAttempts: 3
        waitDuration: 500ms
```

### 6. Retire the legacy vendor product

```markdown
Decommission checklist (guardrail G10/G12):
- [ ] All users provisioned in the SaaS product, none remaining only in the legacy system
- [ ] Data migration validated and signed off
- [ ] Legacy vendor contract termination notice sent per contractual notice period
- [ ] Legacy infrastructure powered off within 60 days of cutover
```

## Guardrail checklist

- [ ] R4 — TPRM assessment complete and on file before integration work starts
- [ ] G5 — SSO federated, SCIM-based provisioning/deprovisioning wired and tested
      (specifically test deprovisioning, not just provisioning)
- [ ] R2 — data classification recorded for what's stored in the SaaS product
- [ ] G4 — disposition record references pattern P8 and the TPRM assessment

## Common pitfalls

- **Testing provisioning but not deprovisioning.** A demo of "new hire gets access
  automatically" is not the same test as "terminated employee loses access
  automatically" — both must be verified before go-live.
- **Migrating data once and never validating it against the source.** Row counts
  matching is necessary but not sufficient — spot-check actual field values and
  referential integrity (step 4).
- **Treating TPRM as a paperwork exercise that runs in parallel with integration
  work** instead of a gate. A data-residency or contract-term finding discovered after
  data migration has already happened is far more expensive to remediate.

## Related

- [`../pattern-catalog.md`](../pattern-catalog.md)
- [`../../03-standards-and-guardrails/guardrail-catalog-regulatory-risk.md`](../../03-standards-and-guardrails/guardrail-catalog-regulatory-risk.md) — R4 TPRM
- [`p09-vendor-cots-cloud-certified-replatform.md`](p09-vendor-cots-cloud-certified-replatform.md) — the path when no SaaS edition exists
