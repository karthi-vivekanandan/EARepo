# Guardrail Catalog — Technology and Cost (G1–G13)

Deliberately small — a catalog nobody can remember is a catalog nobody follows.
Everything below is enforced automatically where technically possible.

| ID | Guardrail | Enforcement |
|---|---|---|
| **G1** | All workloads deploy inside the landing zone (management group / folder hierarchy); no standalone subscriptions or projects. | Org hierarchy + billing controls — automatic |
| **G2** | Infrastructure as code only (Terraform standard); no manual production changes via console. | RBAC/PIM: humans read-only in prod; pipelines deploy |
| **G3** | Baseline policy set: encryption at rest/in transit, no public endpoints on data services, approved-service allowlist, mandatory tags (app-id, owner, data-class, cost-center, environment). | Cloud policy engine deny + tag enforcement |
| **G4** | No migration without a disposition record, data classification, and target pattern reference. | Pipeline gate reading the disposition register |
| **G5** | Identity: federated SSO for all human access; workload identities for services; JIT/PIM for privileged roles; no shared or local accounts. | Landing-zone IAM baseline — automatic |
| **G6** | Paved-road first: deviations from published patterns require an ARB-lite exception with expiry. | Pattern reference validated in pipeline |
| **G7** | FinOps: every app has a budget and alerts at deploy time; non-prod auto-shuts outside hours; rightsizing review mandatory 90 days post-migration; commitment coverage managed centrally. | Budget APIs + scheduler policies + FinOps review |
| **G8** | Cloud-native services are preferred over self-managed equivalents (managed DB over DB-on-VM) unless the exit note for tier-1 services says otherwise. | Pattern catalog + policy allowlist |
| **G9** | One application family, one cloud. Cross-cloud integration only via governed APIs/events. | Placement rule in disposition register; network policy |
| **G10** | Decommission on-prem assets within 60 days of successful cutover; the migration is not "done" — and the team is not credited — until the source is powered off. | Program office tracks decommission lag as a KPI |
| **G11** | Observability standard: golden signals, structured logs, and cost telemetry emitted by every app; both clouds feed one monitoring/SIEM stack. | Platform module defaults — automatic |
| **G12** | (= G10 restated as cost control) Savings are recognized only on decommission evidence, not on migration completion. | FinOps benefits tracking |
| **G13** | No rehost without an approved exception (hard exit event or ≥20–30% evidenced TCO gain, plus a funded 18-month modernization commitment). | ARB-lite gate; disposition register audit |

## Reading this catalog

Notice the structure: G1–G5 are landing-zone defaults that apply the moment a
subscription/project exists — they cost nothing to enforce once the landing zone is
built (see Wave 0 in
[`07-adoption-and-kpis/adoption-path-90-days.md`](../07-adoption-and-kpis/adoption-path-90-days.md)).
G6–G13 are migration-specific and mostly enforced by reading the disposition register
— which is why **G4** (no migration without a disposition record) is the guardrail
that makes most of the others possible: no record, no reference to check against, no
automated enforcement.

A worked illustration of G13 as executable policy is in
[`08-policy-as-code/opa/g13-no-rehost-without-exception.rego`](../08-policy-as-code/opa/g13-no-rehost-without-exception.rego).
