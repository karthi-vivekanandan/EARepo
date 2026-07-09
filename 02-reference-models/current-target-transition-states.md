# Current State, Target State, and Transition Architecture

The transformation is expressed as **four architecture states**, not as a single
current-to-target leap:

```
Current State  →  Transition State 1  →  Transition State 2  →  Target State
```

Each transition state is a stable, operable plateau: the program can pause at any of
them without stranded value, and no plateau depends on the next one starting. This is
the transition architecture leadership steers by — wave plans and per-application
designs are produced *within* it, and progress reporting to the Council is expressed
against these states rather than raw migration counts.

## Why plateaus, not a single cutover

A 4,000+ application program will not execute as a single event. Framing progress as
"we are at Transition State 1" (rather than "38% migrated") ties the reporting to
something durable and independently valuable: at each plateau, what's been moved is
fully operable, decommissioned on schedule, and generating its share of the savings
case — not half-migrated and half-committed.

## Timing and the exit horizon

The plateau dates assume the 3–5 year data-center exit horizon (assumption A2 in
[`07-adoption-and-kpis/assumptions-register.md`](../07-adoption-and-kpis/assumptions-register.md)).
A hard exit cliff (a lease expiry, a forced facility closure) compresses the first two
transition states for the affected sites and unlocks the rehost exception there only
(gap M1 in [`07-adoption-and-kpis/gaps-register.md`](../07-adoption-and-kpis/gaps-register.md))
— it does not change the target state itself.

## What belongs at each plateau

| State | What's true when the program is here |
|---|---|
| **Current State** | Multiple on-premises data centers; 4,000+ application portfolio undispositioned; no capability convergence targets set. |
| **Transition State 1** | Wave 0 complete (landing zones, discovery tooling, FinOps baseline); Stage-1 bulk triage run; Eliminate-class retirements in flight; pilot wave executed end-to-end. |
| **Transition State 2** | Majority of Replatform/Consolidate/Repurchase dispositions executed; capability convergence targets tracking to plan; core banking hollowing underway (data liberation, API facade) without touching core replacement. |
| **Target State** | Formal disposition on 100% of the portfolio; on-premises footprint reduced to the Retain-with-revisit set; primary/secondary cloud placement stable; exit and portability posture documented and examiner-ready per cloud. |
