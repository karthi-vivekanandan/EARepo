# Enterprise Architecture Repository — Multi-Cloud Migration Governance

This repository is a working example of how an Enterprise Architecture (EA) function
organizes and publishes the artifacts that govern a large-scale cloud transformation.
It is built around a single illustrative scenario — **a regional bank migrating a
4,000+ application portfolio to Azure and GCP** — and demonstrates the artifact types
an EA team typically maintains during such a program: principles, standards,
guardrails, patterns, templates, and decision records, organized the way a TOGAF-style
Enterprise Architecture practice and a BIAN-aligned banking capability model would
structure them.

The scenario, figures, and numbers throughout are illustrative (a portfolio/reference
example), not a real institution's data. The structure and the discipline behind it —
guardrails as code, a 7R disposition model, capability-first rationalization, a
lightweight three-tier governance model — are the reusable part.

## Why this repository exists

Architecture review boards and governance documents that live only in slide decks or
a wiki tend to drift out of date and are hard for a distributed team of architects to
navigate. This repo treats EA artifacts like code: version-controlled, reviewable,
cross-linked, and organized so that anyone — a new division architect, an auditor, a
platform engineer — can find the rule that applies to their situation and see exactly
where it came from.

## How to navigate this repository

| Folder | Contains | TOGAF/BIAN lens |
|---|---|---|
| [`00-governance/`](00-governance/README.md) | Operating model, decision rights, exception process, workforce transition | Architecture Governance |
| [`01-principles/`](01-principles/README.md) | The architecture principles register | TOGAF Architecture Principles |
| [`02-reference-models/`](02-reference-models/README.md) | Capability model (BIAN-aligned), current/target/transition states, cloud placement model | TOGAF Architecture Vision & Reference Models |
| [`03-standards-and-guardrails/`](03-standards-and-guardrails/README.md) | The guardrail catalog (technology, cost, regulatory) and the application disposition framework | TOGAF Standards Information Base |
| [`04-patterns/`](04-patterns/README.md) | The migration pattern catalog ("paved road") and anti-patterns | TOGAF Architecture Building Blocks / Solution Patterns |
| [`05-templates/`](05-templates/README.md) | Reusable templates: disposition record, exception request, ADR, cloud eligibility screen | TOGAF Architecture Artifacts |
| [`06-decision-records/`](06-decision-records/README.md) | ADRs capturing the framework's own key architectural positions | Architecture Decision Log |
| [`07-adoption-and-kpis/`](07-adoption-and-kpis/README.md) | Assumptions, gaps, trade-offs, 90-day adoption path, KPIs, savings model | TOGAF Migration Planning & Implementation Governance |
| [`08-policy-as-code/`](08-policy-as-code/README.md) | Illustrative policy-as-code snippets showing how guardrails are enforced, not just documented | Enforcement layer |
| [`GLOSSARY.md`](GLOSSARY.md) | Acronyms and terms used throughout | — |

Each folder has its own `README.md` explaining what belongs there, the template to
follow when adding a new artifact, and links to the related folders.

## Reading order

If you are new to this repository, read in this order:

1. [`00-governance/operating-model.md`](00-governance/operating-model.md) — how decisions get made and where automation replaces review boards
2. [`01-principles/principles-register.md`](01-principles/principles-register.md) — the non-negotiables
3. [`03-standards-and-guardrails/disposition-framework.md`](03-standards-and-guardrails/disposition-framework.md) — how an application's fate is decided
4. [`04-patterns/pattern-catalog.md`](04-patterns/pattern-catalog.md) — how a disposition becomes a design
5. [`05-templates/cloud-eligibility-screen.md`](05-templates/cloud-eligibility-screen.md) — the instrument architects actually run per application

## Contributing a new artifact

- **New principle** → add to [`01-principles/principles-register.md`](01-principles/principles-register.md) using the existing template (Statement / Rationale / Implications).
- **New guardrail** → add to the relevant catalog in [`03-standards-and-guardrails/`](03-standards-and-guardrails/README.md), assign the next ID in sequence (`G##` for technology/cost, `R##` for regulatory/risk), and state the enforcement mechanism — a guardrail without an enforcement mechanism is a suggestion, not a guardrail.
- **New pattern** → add to [`04-patterns/pattern-catalog.md`](04-patterns/pattern-catalog.md) with the next `P##` ID, and add reference implementation stubs under [`08-policy-as-code/`](08-policy-as-code/README.md) if applicable.
- **New architectural position or reversal of an existing one** → record it as an ADR in [`06-decision-records/`](06-decision-records/README.md); never silently edit a past decision's rationale.

## License

Licensed under [GPL-3.0](LICENSE).
