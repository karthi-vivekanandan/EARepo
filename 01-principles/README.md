# 01 — Principles

The architecture principles register: the small set of non-negotiable positions that
every guardrail, pattern, and disposition decision downstream is required to be
consistent with.

## Contents

| File | Covers |
|---|---|
| [`principles-register.md`](principles-register.md) | The full principles register, TOGAF-style (Statement / Rationale / Implications) |

## What a principle is, here

A principle is not a guardrail and not a pattern:

- A **principle** (this folder) states *what we believe and why* — it is stable and
  rarely changes.
- A **guardrail** ([`03-standards-and-guardrails/`](../03-standards-and-guardrails/README.md))
  is a principle made *enforceable* — it has an ID and a stated enforcement mechanism.
- A **pattern** ([`04-patterns/`](../04-patterns/README.md)) is a principle made
  *buildable* — it has a reference implementation.

If you find yourself writing a guardrail with no principle behind it, either the
guardrail is arbitrary or the principle is missing from this register — add it.

## Adding a new principle

Use this template:

```markdown
### AP## — <Short name>

**Statement:** <one sentence, imperative or declarative>

**Rationale:** <why this is true for this program, not architecture theory in general>

**Implications:** <what this rules in, what this rules out, what it costs to violate>
```

> Principles are numbered `AP##` (Architecture Principle) to avoid colliding with the
> `P##` pattern IDs used in [`04-patterns/`](../04-patterns/README.md).
