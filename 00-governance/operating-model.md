# Governance Operating Model

## Design principle: automate the rules, review the exceptions

Traditional architecture review boards cannot process a portfolio of thousands of
applications one at a time; a gate-heavy model becomes the program's bottleneck and
invites shadow workarounds. This model inverts the default: the vast majority of
decisions are pre-made (principles, patterns, and guardrails), enforced automatically
(policy-as-code in the pipeline and cloud control plane), and only genuine deviations
consume human review time.

## Three-tier model

| Tier | Body / mechanism | Cadence and remit |
|---|---|---|
| **Tier 1 — Direction** | Cloud Governance Council (CIO/CTO, CISO, CRO delegate, division CIOs, EA lead, FinOps lead) | Monthly. Owns guardrail catalog changes, placement policy, exception ratification, funding priorities, and regulatory posture. Reports to the technology risk committee. |
| **Tier 2 — Decision** | Architecture Review Board "lite" (EA + platform + security architects) | Weekly, 45 minutes, exception-only agenda. Confirms bulk dispositions, approves deviations (e.g., rehost exceptions, second-cloud placement), grants time-boxed waivers. Standard-pattern migrations do **not** come here. |
| **Tier 3 — Enforcement** | Guardrails-as-code: cloud policy engines (management groups / folder hierarchy), Terraform module library, CI/CD policy checks (e.g., OPA), tagging and budget enforcement | Continuous and automatic. Non-compliant deployments are blocked or flagged at deploy time, not discovered in audit. |

## The paved road

EA publishes a pattern catalog ([`04-patterns/pattern-catalog.md`](../04-patterns/pattern-catalog.md))
with reusable infrastructure-as-code modules, reference pipelines, and pre-approved
service configurations for each pattern. An application that adopts a paved-road
pattern unchanged requires **no architecture review** — its disposition record and
passing policy checks *are* the approval. This is the single most important mechanism
for keeping governance lightweight at large portfolio scale.

Deviation from the paved road requires an ARB-lite exception (see
[`exception-management.md`](exception-management.md)) — the exception process exists
precisely so the paved road doesn't have to bend to every edge case.

## Why this shape

A weekly, 45-minute, exception-only meeting only works if it truly is exception-only.
The mechanism that makes that true is upstream: dispositions are scored, not argued
([`03-standards-and-guardrails/disposition-framework.md`](../03-standards-and-guardrails/disposition-framework.md)),
and standard-pattern adoption is self-certifying via the pipeline. If the paved road
isn't demonstrably faster than the old review path, teams route around it and the
guardrails end up governing an empty road — see
[`workforce-and-skills-transition.md`](workforce-and-skills-transition.md).
