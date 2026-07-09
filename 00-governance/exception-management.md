# Exception Management

Exceptions are the release valve that keeps the paved road (see
[`operating-model.md`](operating-model.md)) from having to bend to every edge case —
and the thing that keeps that release valve from becoming a second, informal paved
road.

## Rules

- **Every exception is time-boxed** (default 12 months), has a named owner, a
  remediation plan, and an expiry action.
- **Exceptions are recorded in the disposition register** and reported to the Council
  monthly; aging exceptions escalate automatically.
- **No permanent exceptions.** An exception that cannot be remediated becomes a formal
  risk acceptance owned by the CRO function — it does not quietly persist as an
  "exception" indefinitely.

## Where this shows up elsewhere

- The most common exception in this framework — an unjustified rehost — is blocked by
  guardrail **G13** unless a hard exit event or an evidenced 20–30% TCO reduction is
  present, *and* a funded 18-month modernization plan is committed. See
  [`03-standards-and-guardrails/guardrail-catalog-technology-cost.md`](../03-standards-and-guardrails/guardrail-catalog-technology-cost.md).
- Use [`05-templates/exception-request-template.md`](../05-templates/exception-request-template.md)
  to submit a new exception for ARB-lite review.
- In a heightened-standards (G-SIB-style) environment, the aging-exception count
  becomes a board-visible metric rather than a Council-level one — see
  [`03-standards-and-guardrails/guardrail-catalog-regulatory-risk.md`](../03-standards-and-guardrails/guardrail-catalog-regulatory-risk.md).
