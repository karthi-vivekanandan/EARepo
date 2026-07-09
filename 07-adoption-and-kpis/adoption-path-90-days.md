# Adoption Path (First 90 Days)

1. **Ratify this framework at the Cloud Governance Council**: assumptions (see
   [`assumptions-register.md`](assumptions-register.md)), trade-off positions (see
   [`trade-offs.md`](trade-offs.md)), and recommended positions on the gaps (see
   [`gaps-register.md`](gaps-register.md)).
2. **Stand up Wave 0**: landing zones on both clouds, discovery tooling across the
   estate, FinOps TCO baseline, guardrails-as-code baseline (G1–G5, R1–R2), disposition
   register.
3. **Run Stage-1 bulk triage** on the first two divisions; queue the Eliminate class
   for retirement immediately (see
   [`../03-standards-and-guardrails/disposition-framework.md`](../03-standards-and-guardrails/disposition-framework.md)).
4. **Publish pattern catalog v1** (P1, P2, P3, P5, P8, P11 minimum) with
   infrastructure-as-code modules and pipeline templates — see
   [`../04-patterns/pattern-catalog.md`](../04-patterns/pattern-catalog.md).
5. **Select and launch the pilot wave** (15–25 apps, ≥2 divisions, ≥4 patterns) and
   exercise the full loop: disposition → pattern → guardrails → cutover →
   decommission → savings evidence.
6. **Report to the board risk committee** on the governance model, regulatory
   guardrails, and concentration-risk posture to establish examiner-ready evidence
   from day one.

## Execution approach beyond day 90: wave planning

- **Wave 0 (foundation):** landing zones on both clouds, discovery tooling deployed
  across the estate, CMDB uplift, FinOps baseline (current TCO per app), pattern
  catalog v1, migration factory stood up, pilot cohort selected.
- **Pilot wave:** 15–25 applications spanning the main patterns (P1, P2, P5, P8 at
  minimum) and at least two divisions. Purpose: validate patterns, pipelines,
  guardrails, and the decommission process end-to-end — not to maximize count.
- **Scale waves:** sequenced by dependency affinity groups (applications sharing
  databases, latency-coupled integrations, or batch chains move together),
  harvested-savings potential, and division readiness — not alphabetically or purely
  by division. Retire/consolidate actions run continuously in parallel; they need no
  factory capacity.
- **Factory vs. product-team split:** the migration factory industrializes
  P1/P2/P3/P5/P10/P11 replatforms at volume; refactors (P4, P7 re-architectures) run
  in owning product teams with their own funding, capped in number per quarter to
  protect delivery capacity.

## Closing note

This framework is intentionally lightweight: a dozen technology/cost guardrails, eight
regulatory guardrails, one decision tree, a pattern catalog, and a weekly 45-minute
exception meeting. Its force comes not from documentation but from automation — the
policies enforce themselves — and from the discipline of refusing migrations that
don't serve the two objectives the program was chartered for: lower cost and a
smaller data-center footprint.
