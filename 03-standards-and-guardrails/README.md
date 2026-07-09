# 03 — Standards and Guardrails

The enforceable rules: how an application's fate is decided, and the small, memorable
set of guardrails that get enforced automatically once that fate is decided.

## Contents

| File | Covers |
|---|---|
| [`disposition-framework.md`](disposition-framework.md) | The two-stage triage process and the 7R decision tree — how an application is dispositioned |
| [`guardrail-catalog-technology-cost.md`](guardrail-catalog-technology-cost.md) | G1–G13: technology and cost guardrails, enforced in the pipeline and control plane |
| [`guardrail-catalog-regulatory-risk.md`](guardrail-catalog-regulatory-risk.md) | R1–R8: regulatory and risk guardrails, plus the heightened-standards (G-SIB) variant |
| [`anti-patterns.md`](anti-patterns.md) | What's explicitly blocked, and why each one seemed reasonable before it wasn't |

## Design constraint: a catalog nobody can remember is a catalog nobody follows

The guardrail catalogs here are deliberately small (13 + 8, not 50+). Every guardrail
states its **enforcement mechanism** — if a rule can't be enforced automatically, it
either needs a manual gate explicitly named in
[`00-governance/operating-model.md`](../00-governance/operating-model.md), or it isn't
a guardrail, it's a guideline, and belongs in
[`01-principles/`](../01-principles/README.md) instead.

## Relationship to patterns

The guardrail catalog says what's disallowed and why. The pattern catalog
([`04-patterns/`](../04-patterns/README.md)) says what to build instead, with a
reference implementation. A guardrail without a corresponding pattern to route
teams toward is a wall with no door.
