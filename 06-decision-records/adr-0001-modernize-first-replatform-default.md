# ADR-0001: Replatform Is the Default Economic Path for the Custom Application Estate

**Status:** Accepted
**Date:** 2026-01-01
**Deciders:** Cloud Governance Council, EA team

## Context

The portfolio's custom estate is majority Java on application servers, needed by the
business but mostly not strategic enough to justify a full rewrite. Two tempting
defaults exist and both are wrong at this scale: rehosting everything (fast, but
usually raises run cost — cloud list-price compute at on-prem utilization, plus
egress, plus unchanged licenses, plus unchanged operations) or refactoring everything
(captures the most value per app, but engineering capacity cannot cover thousands of
rewrites without stalling the program for years).

## Decision

Replatform — containerize, externalize configuration, move the database to a managed
service, keep code change minimal — is the default disposition for the custom
application estate. Refactor is reserved for high-value, long-life applications and is
funded by the owning division. Rehost requires an approved, time-boxed exception
(guardrail G13).

## Consequences

**Easier:** Most of the custom estate captures elasticity, managed operations, and
data-center exit at a fraction of refactor cost and in weeks rather than quarters per
application; migration factory throughput scales because replatforms are
industrializable.

**Harder / foreclosed:** Applications that would benefit from a genuine architectural
rewrite don't get one by default — they must earn it through a business case (see
disposition rule 5 in
[`03-standards-and-guardrails/disposition-framework.md`](../03-standards-and-guardrails/disposition-framework.md)).
This is a conscious trade-off, not an oversight: see
[`07-adoption-and-kpis/trade-offs.md`](../07-adoption-and-kpis/trade-offs.md),
"Modernize-first vs. speed of DC exit."

**Cost to reverse:** High. The migration factory, the pattern catalog (P1–P3, P5,
P10, P11), and the KPI model (paved-road usage ≥80%) are all built around replatform
as the volume path. Reversing this would require re-tooling the factory around a
different default.

## Related

- Principle AP3 in [`01-principles/principles-register.md`](../01-principles/principles-register.md)
- [`04-patterns/pattern-catalog.md`](../04-patterns/pattern-catalog.md)
- Guardrail G13 in [`03-standards-and-guardrails/guardrail-catalog-technology-cost.md`](../03-standards-and-guardrails/guardrail-catalog-technology-cost.md)
