# Savings Model and Business Case

Illustrative until the Wave-0 FinOps baseline replaces it with measured numbers. The
program is chartered for cost reduction, so the EA team owns a CFO-facing benefits
ledger from day one — not only architecture artifacts.

## Illustrative lever economics

| Savings lever | Mechanism | Illustrative impact |
|---|---|---|
| Retire / consolidate (15–25% of portfolio) | Run cost eliminated with zero migration engineering | 10–15% of application run-rate |
| Replatform density | Containers at 3–5× the density of static VMs | 30–50% of infrastructure cost per app |
| Managed data services | Ops offload; license escape (e.g., Oracle → PostgreSQL where feasible) | 20–40% of database TCO |
| Non-production hygiene (G7) | Auto-shutdown outside hours; rightsizing at 90 days | 15–25% of non-prod spend |
| Commitment coverage | Reservations / committed use managed centrally | 20–40% on the committed base |
| Data center exit | Facilities, power, hardware-refresh avoidance | Step change at each DC closure |

## Investment curve

Investment — landing zones, factory, discovery tooling, skills — peaks in years one
and two; the savings curve typically crosses cumulative investment around year three,
and the pilot wave exists partly to replace that rule of thumb with measured numbers.

## Two disciplines that keep the model honest

1. **Savings are recognized only on decommission evidence** (guardrail G12) — never
   on migration completion. See
   [`../06-decision-records/adr-0004-mandatory-decommission-window.md`](../06-decision-records/adr-0004-mandatory-decommission-window.md).
2. **The ledger reports run-rate TCO per application against the pre-migration
   baseline** — never raw infrastructure spend. See principle AP9 in
   [`../01-principles/principles-register.md`](../01-principles/principles-register.md).

Without both disciplines, the savings model can be made to show whatever number is
convenient. With them, it can only show what decommission evidence and the TCO
baseline actually support.
