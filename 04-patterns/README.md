# 04 — Migration Patterns (Paved Road Catalog)

Patterns are the unit of reuse. Each pattern is a pre-approved way to satisfy a
disposition — an application that adopts a paved-road pattern unchanged requires no
architecture review (see
[`00-governance/operating-model.md`](../00-governance/operating-model.md)).

## Contents

| File | Covers |
|---|---|
| [`pattern-catalog.md`](pattern-catalog.md) | P1–P12: the archetype-to-pattern mapping with Azure and GCP reference targets |
| [`ai-and-agentic-workloads.md`](ai-and-agentic-workloads.md) | Why AI/agentic workloads (P12) get a platform position rather than case-by-case approval |
| [`implementation-guides/`](implementation-guides/README.md) | Development-team-facing how-to for every pattern: before/after, step-by-step code (Dockerfiles, Kubernetes, Terraform for Azure + GCP, pipeline gates), guardrail checklist, common pitfalls |

## What ships with a pattern

Each pattern is meant to ship with (not all reference implementations are included in
this portfolio repo — see [`08-policy-as-code/`](../08-policy-as-code/README.md) for
illustrative examples):

- A reference architecture diagram
- Infrastructure-as-code modules (Terraform)
- Pipeline templates
- A pre-approved security configuration

## Extending the catalog

The catalog reflects a Java-majority custom application estate — EA extends it as new
archetypes surface (e.g., a .NET estate, a mainframe-adjacent COBOL satellite class).
Add a new pattern to [`pattern-catalog.md`](pattern-catalog.md) with the next `P##` ID,
and make sure it maps back to a disposition in
[`03-standards-and-guardrails/disposition-framework.md`](../03-standards-and-guardrails/disposition-framework.md)
— a pattern with no disposition that routes to it will never get used.
