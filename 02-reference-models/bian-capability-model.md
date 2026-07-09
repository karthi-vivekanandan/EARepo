# Business Capability Model (BIAN-Aligned)

## Rationalize by capability first

Dispositions are decided application by application (see
[`03-standards-and-guardrails/disposition-framework.md`](../03-standards-and-guardrails/disposition-framework.md)),
but rationalization *targets* are set capability by capability. Before Stage-1 triage,
each division's applications are mapped to a business capability model — the BIAN
service landscape as the banking reference — and the Council agrees a convergence
target per capability.

This is what prevents thousands of individual decisions from faithfully re-creating
today's duplication in the cloud: the Consolidate disposition rule executes targets
that are set here, and the capability map is the artifact business divisions actually
recognize themselves in — nobody in the business argues about "application XYZ," but
everyone recognizes "we have seven systems doing payments execution."

Counts below are illustrative until discovery completes. The mechanism is the point:
capability convergence targets are agreed with divisions *before* application-level
dispositions begin, and every disposition record carries its capability reference.

## Illustrative capability convergence targets

| Capability (BIAN-aligned) | Apps today | Target | Rationalization emphasis |
|---|---|---|---|
| Payments execution | 7 | 2 | Consolidate; replatform survivors |
| Customer onboarding & KYC | 6 | 2 | Consolidate; SaaS workflow where data classification permits |
| Lending origination | 9 | 3 | One per product line; refactor the strategic engine |
| Document & content management | 14 | 2 | Repurchase (SaaS ECM); archive the remainder |
| Regulatory & finance reporting | 11 | 3 | Re-architect onto the data platform |
| Collections & recovery | 5 | 1 | Consolidate cross-division |
| HR, service desk, collaboration | 20+ | SaaS | Repurchase — commodity capabilities |
| Core deposits & ledger | Mainframe | Retain + hollow | See disposition framework, "hollow the core" |

## How to use this model

1. Map every application in a division's portfolio to exactly one capability from this
   list (extend the list as new capabilities surface — it is intentionally not
   exhaustive here).
2. Agree the "Target" column with the division *before* Stage-1 bulk triage starts for
   that division.
3. Every disposition record (see
   [`05-templates/disposition-record-template.md`](../05-templates/disposition-record-template.md))
   carries the capability reference, so consolidation progress can be reported by
   capability, not just by application count.
