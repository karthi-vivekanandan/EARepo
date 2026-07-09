# ADR-0004: On-Premises Decommission Happens on a Fixed Clock; Savings Are Recognized Only on That Evidence

**Status:** Accepted
**Date:** 2026-01-01
**Deciders:** Cloud Governance Council, EA team

## Context

Migration programs routinely report high "migrated" percentages while the on-premises
footprint and its cost base stay largely flat, because decommissioning the source
system is treated as a follow-up task with no deadline and no owner once the new
environment is live. This directly undermines both of the program's chartering
objectives (cost reduction, footprint reduction).

## Decision

On-premises source systems are decommissioned within a fixed window (default 60 days)
after a successful cutover — guardrail G10. A migration is not counted complete, and
the team is not credited, until the source is powered off. Savings are recognized in
the benefits ledger only on decommission evidence, never on cutover completion —
guardrail G12.

## Consequences

**Easier:** The savings and footprint-reduction case reported to the CFO and the board
is real, not aspirational; program KPIs (decommission lag, target ≤60 days) create a
forcing function that keeps teams from treating cutover as "done."

**Harder / foreclosed:** Teams cannot claim migration credit for work that hasn't
actually retired the source system, even under pressure to show progress; records
retention and legal-hold capability must be proven — restore tested — before
decommission, which adds a verification step some teams will experience as friction.

**Cost to reverse:** Low mechanically (it's a policy, not infrastructure), but high in
credibility: the entire savings model in
[`07-adoption-and-kpis/savings-model.md`](../07-adoption-and-kpis/savings-model.md)
depends on this discipline holding. Loosening it would make every prior savings claim
suspect retroactively.

## Related

- Principle AP1, AP5 in [`01-principles/principles-register.md`](../01-principles/principles-register.md)
- Guardrails G10, G12 in [`03-standards-and-guardrails/guardrail-catalog-technology-cost.md`](../03-standards-and-guardrails/guardrail-catalog-technology-cost.md)
- [`07-adoption-and-kpis/savings-model.md`](../07-adoption-and-kpis/savings-model.md)
