# 05 — Templates

The forms architects actually fill out. If a governance rule in
[`00-governance/`](../00-governance/README.md) or a guardrail in
[`03-standards-and-guardrails/`](../03-standards-and-guardrails/README.md) requires a
record to exist, the template for that record lives here.

## Contents

| File | Used for |
|---|---|
| [`cloud-eligibility-screen.md`](cloud-eligibility-screen.md) | The 15-question screen run on every application before migration — the framework compressed into a single instrument |
| [`disposition-record-template.md`](disposition-record-template.md) | The record created for every application once dispositioned (required by guardrail G4) |
| [`exception-request-template.md`](exception-request-template.md) | Requesting a time-boxed deviation from a guardrail or pattern, for ARB-lite review |
| [`adr-template.md`](adr-template.md) | Recording a significant architectural decision — see [`06-decision-records/`](../06-decision-records/README.md) for worked examples |

## Convention

Every template in this folder is a `.md` file with fillable fields marked `_[...]_`.
Completed instances (e.g., an actual disposition record for a named application) are
not committed to this repository — they belong in the program's disposition register
system. This repo holds the *templates*, not the *instances*.
