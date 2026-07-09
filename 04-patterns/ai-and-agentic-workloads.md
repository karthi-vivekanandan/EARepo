# AI and Agentic Workloads — A Platform Position, Not Point Solutions

Pattern **P12** is deliberately expanded beyond a one-line catalog entry: AI workloads
are the fastest-growing source of ungoverned cloud adoption, so they get a platform,
not case-by-case approvals.

## The platform position

The designated AI platform is the GCP-native ML platform (adjacent to the data
platform, the default), with the Azure equivalent serving workloads whose data gravity
is Azure-placed. No production AI workload runs outside the designated platforms —
enforced in the pipeline the same way as every other guardrail (see principle AP11 in
[`01-principles/principles-register.md`](../01-principles/principles-register.md)).

## What the platform ships

The platform ships shared, pre-approved components so individual teams don't
reinvent (or under-govern) them:

- **A model gateway** — usage policy, cost attribution, prompt/response logging to
  the SIEM.
- **Retrieval patterns** that ground on governed data products only — never direct
  database scraping (consistent with guardrail AP10, cross-cloud data governance).
- **Agent orchestration** with tool allowlists and human-in-the-loop approval for
  customer-impacting actions.
- **Evaluation harnesses** run before and after deployment.

## Model risk management

Model risk management follows the standard supervisory guidance for model risk (e.g.,
SR 11-7 in a US banking context): every model and agent is inventoried, tiered by
materiality, and validated proportionately to its tier.

## Eligibility

AI use cases pass the standard eligibility screen
([`05-templates/cloud-eligibility-screen.md`](../05-templates/cloud-eligibility-screen.md))
**plus an AI addendum**:

- Data grounding source
- Model risk tier
- The named human accountable for the agent's actions

An AI workload that can't answer these three questions doesn't go to production,
regardless of how compelling the use case is — this is the same "automate the rules,
review the exceptions" discipline (principle AP7) applied to the newest and least
understood workload class in the portfolio.
