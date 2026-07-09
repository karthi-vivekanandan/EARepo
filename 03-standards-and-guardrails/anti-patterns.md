# Anti-Patterns (Blocked by Guardrails)

Each of these seemed reasonable in isolation — that's exactly why they're written
down explicitly rather than left to judgment.

- **Unjustified rehost** — VMs copied as-is with no TCO evidence and no modernization
  commitment. Blocked by **G13**. See
  [`disposition-framework.md`](disposition-framework.md#why-rehost-is-the-exception-not-the-rule).

- **Splitting one application across two clouds** — chatty tiers in different clouds
  incur latency and egress cost that erodes the savings case. Blocked by **G9**.

- **Building a lowest-common-denominator abstraction layer over both clouds "for
  portability"** — this forfeits the managed-service value that funds the program.
  Portability is handled per-workload-class (containers for custom apps, documented
  exit plans for tier-1 services — see guardrail **R3**), not by abstracting
  everything behind a common interface that degrades to the weakest platform's
  capabilities.

- **Migrating a database without its latency-coupled application, or vice versa** —
  dependency groups move together. See the wave-planning approach in
  [`07-adoption-and-kpis/adoption-path-90-days.md`](../07-adoption-and-kpis/adoption-path-90-days.md).

- **Re-creating the on-premises operating model in the cloud** — static sizing, manual
  change tickets for elastic resources, 24×7 non-production environments. This is the
  single most common way a rehost-style migration silently reproduces on-prem cost
  structure in a more expensive venue. Guardrail **G7** (FinOps: non-prod auto-shutdown,
  mandatory rightsizing review) exists specifically to catch this pattern.

## Why these are guardrails and not just advice

Each anti-pattern above corresponds to a guardrail with a stated enforcement
mechanism, not just a written warning. An anti-pattern without an enforcement
mechanism behind it is a lesson learned once and then re-learned by the next team —
see principle AP7 in
[`01-principles/principles-register.md`](../01-principles/principles-register.md).
