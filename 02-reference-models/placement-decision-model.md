# Multi-Cloud Placement Guidance (Azure vs. GCP)

## Operating stance

Two clouds are strategic, but symmetrical, unconstrained use of both would double
platform engineering, security tooling, and skills cost while halving commercial
leverage per provider. The recommended stance:

- **Designate a primary cloud** for the transactional application estate (the bulk of
  the portfolio). For an organization with a heavy Microsoft footprint (Active
  Directory/Entra ID, M365, a significant Windows estate), Azure is the natural primary
  for applications — validate against the actual estate and commercial negotiations
  rather than assuming.
- **Designate the second cloud** for defined workload classes where it is
  differentiated: the enterprise data and analytics platform, AI/ML and agentic
  workloads, and selected digital-channel or container-native workloads.
- **Both landing zones are production-grade** — the second cloud is not a sandbox; it
  is also the credible exit option regulators expect (see
  [`03-standards-and-guardrails/guardrail-catalog-regulatory-risk.md`](../03-standards-and-guardrails/guardrail-catalog-regulatory-risk.md)).

## Placement decision factors

| Factor | Points to Azure | Points to GCP |
|---|---|---|
| Data gravity | App is chatty with systems already on Azure | App feeds/consumes the analytical data platform |
| Ecosystem adjacency | Entra ID-integrated, .NET/Windows components, M365 integration | Kubernetes-native, OSS-first stack, heavy data/ML pipelines |
| Vendor certification | Vendor certifies Azure only | Vendor certifies GCP only |
| Workload class | Line-of-business transactional apps, VDI, Windows file services | Analytics, ML/AI, streaming, high-scale data-store needs |
| Commercial | Better fit under the Microsoft enterprise agreement | Better fit under Google commit-based economics |
| Latency adjacency | Must sit near Azure-placed dependencies | Must sit near GCP-placed dependencies |

## Placement rules

- **One application, one cloud** — see principle AP4 and guardrail G9. Application
  families (an app plus its latency-coupled dependencies and database) are placed as a
  unit.
- **Data flows across clouds go through governed integration points** — managed APIs,
  event streams, or scheduled replication — never ad-hoc database links. Cross-cloud
  egress cost is part of the placement business case.
- **Concentration risk is reviewed annually at Council level**: the organization should
  be able to demonstrate to examiners which critical services depend on which
  provider, and what the substitution posture is.
- **DR strategy is intra-cloud** (multi-region within the chosen provider) by default.
  Cross-cloud DR is reserved for a small tier-0 set where the business case survives
  the engineering cost — it is not the default.

## Data architecture across two clouds

Placement rules move applications; data needs its own architecture. The enterprise
analytical spine sits in one designated cloud data platform; operational data stays
with its owning application under the one-cloud rule (G9). Between the two sit three
explicit constructs:

1. **Data domains and golden sources.** Every data domain has a named owner and one
   declared system of record. Migration must never fork a golden source — an
   application move that would duplicate a system of record is blocked at
   *disposition*, not discovered in production.
2. **Data products as the cross-cloud interface.** Analytical data crosses clouds only
   as governed data products — published schema, quality SLOs, data classification,
   and lineage captured in the pipeline. Ad-hoc extracts and database links are
   blocked (see AP10).
3. **Retention before decommission.** Records retention and legal hold move to
   immutable cloud storage and are proven — restore tested — before any source system
   is powered off, keeping the decommission window (guardrail G10) compatible with
   records and financial-crime retention obligations.
