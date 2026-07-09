# Program KPIs and Success Measures

## Success measures (by program objective)

| Objective | Measure | Target discipline |
|---|---|---|
| Cost reduction | Run-rate TCO per application vs. on-prem baseline; total infrastructure spend | Baseline captured before wave 1; measured quarterly |
| Footprint reduction | Data center racks / kW / floor space retired; server count | Decommission within 60 days of cutover (guardrail G12) |
| Portfolio hygiene | % of applications with a formal disposition; % retired or consolidated | 100% dispositioned within 12 months |
| Velocity | Applications migrated or retired per quarter; % using paved-road patterns | ≥80% of migrations on standard patterns |
| Risk | Guardrail violations, exception count and age, post-migration incident rate | Exceptions time-boxed; zero unresolved criticals |

## Program KPIs (operational cadence)

- % of portfolio with formal disposition (target: 100% in 12 months); % retired/consolidated.
- Applications migrated or retired per quarter; % on paved-road patterns (target ≥80%).
- Decommission lag (cutover → power-off, target ≤60 days); data-center kW and racks
  retired.
- Run-rate TCO per application vs. baseline; cloud spend vs. commit coverage;
  rightsizing actions closed.
- Open exceptions and their age; guardrail violations; post-migration incident rate
  vs. pre-migration.

## Why "% migrated" is not on this list

Notice that raw migration count is absent from both tables. It appears only as an
input to velocity, never as a standalone success measure — consistent with principle
AP1 (cost and footprint reduction are the objective; cloud presence is not). Reporting
progress against the transition architecture states
([`../02-reference-models/current-target-transition-states.md`](../02-reference-models/current-target-transition-states.md))
keeps the Council's attention on outcomes rather than activity.
