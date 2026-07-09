# ADR-0002: Zero-Engineering Dispositions Are Exhausted Before Migration Engineering Is Spent

**Status:** Accepted
**Date:** 2026-01-01
**Deciders:** Cloud Governance Council, EA team

## Context

Migration engineering capacity (the factory, refactor teams) is the scarcest resource
in a transformation of this size. Applications get assessed one at a time, and without
an explicit ordering rule, there is a natural bias toward migrating first and asking
"could this have been retired?" only if someone happens to notice.

## Decision

The disposition decision tree is applied **in order**, and the first matching rule
wins: Retire, then Consolidate, then Repurchase, are checked and exhausted before
Refactor, Replatform, Retain, or Rehost are even considered. See
[`03-standards-and-guardrails/disposition-framework.md`](../03-standards-and-guardrails/disposition-framework.md).

## Consequences

**Easier:** The cheapest savings (15–25% of the portfolio, by target) are harvested
with zero migration engineering, freeing factory and refactor capacity for
applications that actually need it. Capability-level consolidation (see
[`02-reference-models/bian-capability-model.md`](../02-reference-models/bian-capability-model.md))
happens before the cloud makes duplication expensive to unwind.

**Harder / foreclosed:** Business divisions may be asked to give up applications they
have an emotional or political attachment to, even when usage evidence says otherwise
— see the "Aggressive retirement vs. business disruption" trade-off in
[`07-adoption-and-kpis/trade-offs.md`](../07-adoption-and-kpis/trade-offs.md).

**Cost to reverse:** Low technically, high politically. Reversing the ordering (e.g.,
migrating first, rationalizing later) would require rebuilding the decision tree, but
the larger cost is that duplication gets re-created in the new environment and is
harder to retire post-migration than pre-migration.

## Related

- Principle AP2 in [`01-principles/principles-register.md`](../01-principles/principles-register.md)
- [`02-reference-models/bian-capability-model.md`](../02-reference-models/bian-capability-model.md)
