# Operating-Model and Workforce Transition

Governance changes fail on people, not policy, so the operating model names the
people explicitly rather than assuming they materialize.

## EA as a division-facing pool

The EA function operates as a division-facing pool: each division is served by named
enterprise architects accountable for that division's disposition throughput and
eligibility decisions. EAs run the cloud eligibility screen
([`05-templates/cloud-eligibility-screen.md`](../05-templates/cloud-eligibility-screen.md))
as a service with a published SLA — **five business days from complete submission** —
not as a queue applications wait in indefinitely.

## Platform engineering

Platform engineering teams, one per cloud, build and run the landing zones, the
infrastructure-as-code module library, and the policy baseline. The migration factory
itself is staffed as a mixed partner/internal team with contractual
skill-absorption targets, so the capability stays inside the organization when the
partner engagement ends.

## Skills transition

Skills transition is role-based:

- Cloud and Kubernetes certification paths for the application engineering population
- FinOps literacy for application owners
- A champions network inside each division

Adoption is measured by **paved-road usage** (KPI: ≥80% of migrations on standard
patterns — see [`07-adoption-and-kpis/program-kpis-and-success-measures.md`](../07-adoption-and-kpis/program-kpis-and-success-measures.md)),
not training completions. Training that isn't reflected in adoption behavior hasn't
transferred the skill.

## The message to divisions

> More autonomy, fewer meetings.

The paved road must be demonstrably faster than the old review path, or teams will
route around it — and the guardrails will end up governing an empty road. This is why
the operating model in [`operating-model.md`](operating-model.md) treats the SLA and
the "no review needed for paved-road adoption" rule as load-bearing, not aspirational.
