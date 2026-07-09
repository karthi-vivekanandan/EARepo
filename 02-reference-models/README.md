# 02 — Reference Models

The shared models that give everyone in the program — division architects, platform
teams, the Council — a common map to point at: what capability an application serves,
where the program is going, and which cloud a workload belongs on.

## Contents

| File | Covers |
|---|---|
| [`current-target-transition-states.md`](current-target-transition-states.md) | The four architecture states (current → transition 1 → transition 2 → target) the program steers by |
| [`bian-capability-model.md`](bian-capability-model.md) | The BIAN-aligned business capability model used to anchor rationalization targets |
| [`placement-decision-model.md`](placement-decision-model.md) | Criteria and rules for what lands on Azure vs. GCP, and how data crosses clouds |
| [`assessment-dimensions.md`](assessment-dimensions.md) | The dimensions and data sources used to score an application for disposition |

## Why reference models before patterns

Patterns ([`04-patterns/`](../04-patterns/README.md)) tell you *how* to build
something. Reference models tell you *where it belongs* and *whether it should exist
at all* in its current form. Skipping straight to patterns without capability
rationalization ([`bian-capability-model.md`](bian-capability-model.md)) is how a
program ends up migrating duplication into the cloud instead of removing it.
