# 00 — Governance

How decisions get made, by whom, and why most of them never require a meeting.

## Contents

| File | Covers |
|---|---|
| [`operating-model.md`](operating-model.md) | The three-tier governance model (Direction / Decision / Enforcement) and the "paved road" mechanism that keeps governance lightweight at portfolio scale |
| [`decision-rights-raci.md`](decision-rights-raci.md) | Who owns which decision, RACI-style |
| [`exception-management.md`](exception-management.md) | How deviations from the paved road are requested, time-boxed, and escalated |
| [`workforce-and-skills-transition.md`](workforce-and-skills-transition.md) | The people plan behind the model — governance changes fail on people, not policy |

## Design principle

> Automate the rules, review the exceptions.

A gate-heavy review process cannot process a portfolio of thousands of applications
without becoming the program's bottleneck — and a bottleneck invites shadow
workarounds. This governance model inverts the default: most decisions are pre-made
(principles, patterns, guardrails), most enforcement happens automatically in the
pipeline and cloud control plane, and human review time is reserved for genuine
exceptions.

## How this folder relates to the rest of the repository

- The guardrails this model *enforces* live in [`03-standards-and-guardrails/`](../03-standards-and-guardrails/README.md).
- The patterns that make the "paved road" pavable live in [`04-patterns/`](../04-patterns/README.md).
- The templates architects fill out to interact with this model live in [`05-templates/`](../05-templates/README.md).
