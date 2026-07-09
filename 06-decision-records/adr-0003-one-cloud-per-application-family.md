# ADR-0003: An Application Family Is Never Split Across Azure and GCP

**Status:** Accepted
**Date:** 2026-01-01
**Deciders:** Cloud Governance Council, EA team

## Context

With two strategic clouds, there's a temptation to place individual tiers of an
application wherever seems locally optimal — the web tier on one cloud, the database
on another, an integration on a third. This looks flexible per-component but ignores
the latency and egress cost of chatty cross-cloud communication, and it multiplies the
operational and security surface the platform teams must support.

## Decision

An application and its latency-coupled dependencies (database, integration tiers,
batch chains) are placed in a single cloud as a unit — enforced as guardrail G9. Data
crosses clouds only through governed products (APIs, event streams, scheduled
replication), never ad-hoc links.

## Consequences

**Easier:** Placement decisions are made once per application family, not once per
component; network policy and cost attribution stay legible; concentration-risk
reporting (guardrail R8) can actually answer "which provider does this business
service depend on."

**Harder / foreclosed:** Teams cannot cherry-pick the "best" cloud service for every
individual component of an application — a workload that would ideally split its
database and compute across providers must instead choose the one cloud that's the
better overall fit, per the factors in
[`02-reference-models/placement-decision-model.md`](../02-reference-models/placement-decision-model.md).

**Cost to reverse:** Moderate. Network policies and the placement field in the
disposition record schema would need to support multi-cloud application families,
and the anti-pattern guidance in
[`03-standards-and-guardrails/anti-patterns.md`](../03-standards-and-guardrails/anti-patterns.md)
would need updating.

## Related

- Principle AP4 in [`01-principles/principles-register.md`](../01-principles/principles-register.md)
- Guardrail G9 in [`03-standards-and-guardrails/guardrail-catalog-technology-cost.md`](../03-standards-and-guardrails/guardrail-catalog-technology-cost.md)
- [`02-reference-models/placement-decision-model.md`](../02-reference-models/placement-decision-model.md)
