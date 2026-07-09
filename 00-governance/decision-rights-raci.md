# Decision Rights (RACI-lite)

| Decision | Owner | Consulted / informed |
|---|---|---|
| Guardrail catalog, patterns, placement policy | EA team (ratified by Council) | CISO, CRO, division architects |
| Application disposition (standard path) | Division architect + EA reviewer, using the scoring model | App owner, ARB-lite (informed via log) |
| Disposition exceptions (incl. any rehost) | ARB-lite | Council (ratifies monthly) |
| Landing zone and platform standards | Platform engineering teams | EA, security |
| Wave sequencing and factory capacity | Migration program office | Divisions, EA |
| Cloud commercial commitments | FinOps + procurement | Council |

## Reading this table

The pattern to notice: **only two rows require a standing committee** (disposition
exceptions, cloud commercial commitments). Everything else is owned by the team
closest to the work, operating inside guardrails set once at the top. This is the
practical expression of the design principle in
[`operating-model.md`](operating-model.md) — decision rights are distributed so that
the two-tier review structure doesn't become a queue.
