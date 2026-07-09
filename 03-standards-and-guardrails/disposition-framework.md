# Application Assessment and Disposition Framework

## Two-stage triage at portfolio scale

Deep-assessing thousands of applications individually is neither feasible nor
necessary. Assessment runs in two stages:

- **Stage 1 — Bulk triage (all applications).** Automated discovery data
  (utilization, dependencies, tech stack) plus a short owner questionnaire feed a
  **TIME** classification: Tolerate, Invest, Migrate, Eliminate. This is done in bulk,
  division by division, and immediately harvests the cheapest savings — Eliminate
  candidates (unused, duplicative, end-of-life apps) are queued for retirement with no
  migration engineering at all.
- **Stage 2 — Disposition scoring (surviving applications).** Applications not
  eliminated are scored on the dimensions in
  [`02-reference-models/assessment-dimensions.md`](../02-reference-models/assessment-dimensions.md)
  and routed through the decision tree below to one of the 7R dispositions. Only
  ambiguous or high-risk cases (expected less than 10%) receive a manual deep-dive.

## Disposition decision tree (7R)

Applied in order; **the first matching rule wins**. The order is deliberate: it
exhausts the zero-engineering options (retire, consolidate, repurchase) before any
migration effort is spent — see principle AP2.

1. **Retire.** Is the application still needed? If usage is near zero, the business
   capability is obsolete, or a system of record already duplicates it → decommission.
   Target: harvest 15–25% of the portfolio here.
2. **Consolidate.** Do multiple divisions run overlapping applications for the same
   capability? → converge on one, retire the rest. Executed as a business change
   project, not a migration. Targets come from the capability model — see
   [`02-reference-models/bian-capability-model.md`](../02-reference-models/bian-capability-model.md).
3. **Repurchase (SaaS).** Does a mature SaaS product cover the capability, and do data
   classification and third-party risk assessment permit it? → replace and retire.
   Default for commodity capabilities (HR, CRM, service desk, collaboration,
   marketing).
4. **Vendor COTS path.** For vendor products: adopt the vendor's SaaS edition if
   acceptable (→ Repurchase); if the vendor certifies a cloud deployment, replatform
   it onto the designated cloud at a contract or hardware refresh event; if the vendor
   has no viable cloud path → Retain until contract expiry, and flag for product
   substitution.
5. **Refactor / Re-architect.** Custom application with high business value and long
   expected life ("Invest" class) → rebuild toward cloud-native (see patterns P4–P6 in
   [`04-patterns/pattern-catalog.md`](../04-patterns/pattern-catalog.md)). Funded by
   the owning division with a business case; capacity-limited by design.
6. **Replatform.** Custom application that is needed but not strategic → **the default
   economic path**: containerize onto managed Kubernetes or a managed runtime, move
   the database to a managed service, keep code change minimal. This captures most of
   the cloud benefit (elasticity, managed ops, data-center exit) at a fraction of
   refactor cost.
7. **Retain (with revisit date).** Hard blockers: mainframe-adjacent latency,
   unsupported dependencies, regulatory pinning, or negative cloud TCO after license
   effects → stay on-prem in a consolidated footprint. Every Retain carries a
   mandatory revisit date (principle AP12); "Retain" is a parked decision, not a
   permanent one.
8. **Rehost — exception only.** Lift-and-shift is permitted only when (a) a hard exit
   event (lease/data-center closure/hardware end-of-life) forces movement before a
   better disposition can be executed, **or** (b) rehosting yields an immediate,
   evidenced TCO reduction ≥ 20–30%, **and** in both cases a funded modernization plan
   (to replatform or retire) is committed within 18 months. Rehost without such
   justification is blocked by guardrail G13 — see
   [`guardrail-catalog-technology-cost.md`](guardrail-catalog-technology-cost.md).

## Why rehost is the exception, not the rule

The program objective is cost reduction and footprint reduction — not "presence in the
cloud" (principle AP1). Rehost moves the footprint but usually raises run cost: cloud
list-price compute running 24×7 at on-prem utilization patterns, plus egress, plus
unchanged licenses and unchanged operations, routinely exceed the marginal cost of
depreciated on-prem hardware. The savings in cloud come from elasticity, managed
services, density (containers), and decommissioning — not from relocation alone.
Replatform is therefore the floor for custom applications; rehost survives only as a
bridge tactic under a hard constraint, and always with a committed follow-up.

## Core banking and mainframe adjacency — hollow the core

The core banking platform is dispositioned Retain-with-revisit, but it is not ignored
— it is **hollowed**. Three moves run inside the program without touching core
replacement:

- **Data liberation.** Core data is replicated outward by change-data-capture into the
  cloud data platform, so analytics, reporting, and AI workloads leave the mainframe
  without new consumption load on it. Read workloads move first; the system of record
  stays where it is.
- **API facade.** Core transactions are exposed through a managed API layer, and every
  new digital capability builds cloud-native against those stable contracts. A
  guardrail applies: no new direct integration to the core — everything goes via the
  facade. This stops the coupling problem growing while the core decision is pending.
- **Satellite modernization.** Mainframe-adjacent batch, reporting, and file-transfer
  satellites replatform where latency tolerance permits, shrinking the retained
  footprint around the core.

Facade adoption and core-adjacent load relief are tracked as program KPIs. Core
replacement itself remains a separate decision with its own governance — but by the
time that decision is made, the core is smaller, decoupled, and surrounded by exits
rather than dependencies.
