# ADR-0005: A Primary Cloud Is Designated for the Transactional Estate Rather Than Symmetric Dual-Cloud Use

**Status:** Accepted
**Date:** 2026-01-01
**Deciders:** Cloud Governance Council, EA team

## Context

Both clouds are strategic — the program needs a credible multi-cloud posture for
regulatory substitution expectations and to capture each platform's differentiated
strengths. But symmetrical, unconstrained use of both clouds for every workload class
would double platform engineering, security tooling, and skills investment while
halving commercial leverage with either provider.

## Decision

One cloud is designated primary for the bulk transactional application estate, chosen
based on actual ecosystem adjacency (identity platform, existing Windows/.NET estate,
commercial terms) rather than by splitting workloads evenly. The second cloud is
designated for specific differentiated workload classes: the enterprise data and
analytics platform, AI/ML and agentic workloads, and selected digital-channel or
container-native workloads. Both landing zones remain production-grade — the second
cloud is not a sandbox.

## Consequences

**Easier:** Platform engineering and security tooling investment concentrates instead
of doubling; commercial negotiating leverage stays meaningful with each provider;
placement decisions for the bulk of the portfolio become a default rather than a
per-application debate.

**Harder / foreclosed:** Teams cannot choose either cloud freely per application based
on local preference; the "primary cloud" designation must be revisited if the
ecosystem balance genuinely shifts (e.g., a major identity platform migration), which
this ADR does not anticipate on its own.

**Cost to reverse:** High. Landing zones, platform teams, Terraform module libraries,
and the placement decision model
([`02-reference-models/placement-decision-model.md`](../02-reference-models/placement-decision-model.md))
are all built around an asymmetric primary/secondary split. Moving to full symmetry
would roughly double steady-state platform engineering headcount.

## Related

- Principle AP4 in [`01-principles/principles-register.md`](../01-principles/principles-register.md)
- [`02-reference-models/placement-decision-model.md`](../02-reference-models/placement-decision-model.md)
- "Two clouds vs. operational complexity" in [`07-adoption-and-kpis/trade-offs.md`](../07-adoption-and-kpis/trade-offs.md)
