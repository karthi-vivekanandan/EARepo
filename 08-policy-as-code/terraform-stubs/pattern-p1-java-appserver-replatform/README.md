# Pattern P1 — Java-on-App-Server Replatform (Terraform Stub)

Illustrative reference implementation for pattern **P1** in
[`04-patterns/pattern-catalog.md`](../../../04-patterns/pattern-catalog.md): a Java
application currently on WebLogic/WebSphere/JBoss, replatformed onto containers on
managed Kubernetes with a managed database, targeting Azure (AKS + Azure Database for
PostgreSQL Flexible Server).

This is a **module skeleton**, not a deployable stack: no backend is configured, no
provider credentials are set, and resource arguments are illustrative rather than
exhaustive. Its purpose is to show how the guardrails in
[`03-standards-and-guardrails/`](../../../03-standards-and-guardrails/README.md) show
up as concrete Terraform arguments — every guardrail referenced in a comment maps to
a real argument, not just a naming convention.

## Files

- [`variables.tf`](variables.tf) — inputs, including the disposition-record fields
  guardrail **G4** requires before this module can be planned
- [`main.tf`](main.tf) — the AKS cluster reference, containerized app deployment
  reference, and managed PostgreSQL server, with G3/G5/G9 guardrails expressed as
  arguments
- [`outputs.tf`](outputs.tf) — outputs a platform pipeline would read to wire in
  observability (guardrail G11) and FinOps tagging (guardrail G7)

## Guardrails illustrated here

| Guardrail | Where it shows up |
|---|---|
| G3 (baseline policy: tags, no public data endpoints, encryption) | `public_network_access_enabled = false` on the database; `tags` block on every resource |
| G4 (no migration without disposition record) | `var.disposition_record_id` is a required input with no default |
| G5 (federated identity, no local accounts) | `azuread_authentication_enabled = true` on the database; no admin password variable |
| G7 (FinOps: budget/tag-driven cost attribution) | `cost_center` tag propagated to every resource |
| G9 (one application family, one cloud) | Single `azurerm_resource_group` scope for app + database — no cross-cloud references |
