# Assumptions Register

These assumptions were required to construct the framework. Each should be validated
with program leadership; where an assumption fails, the affected sections are noted.

| # | Assumption | If wrong, impact |
|---|---|---|
| **A1** | US regulatory context applies: FFIEC IT handbooks, interagency third-party risk management guidance (2023), GLBA Safeguards, SOX, and state privacy laws. No data-residency obligations outside the US. | Regulatory guardrails must be re-localized; region allowlists change. |
| **A2** | There is no hard, near-term data-center exit cliff (e.g., lease expiry < 18 months). The DC exit horizon is 3–5 years. | A hard cliff justifies broader use of rehost/relocate as a bridge; revisit the disposition framework's rehost rule. |
| **A3** | Core banking / mainframe platforms are out of scope for cloud migration in this phase and are treated as Retain-with-revisit-date. | If core is in scope, a dedicated core-modernization workstream with its own governance is required. |
| **A4** | Cloud landing zones (identity federation, network hub, logging, policy baseline, FinOps tagging) will be completed on both clouds before wave 1 — "Wave 0." | Migrating without landing zones invalidates most automated guardrails. |
| **A5** | The CMDB exists but is incomplete/stale; automated discovery tooling will be deployed to validate inventory, dependencies, and utilization. | Disposition scoring cannot run at portfolio scale without reliable data. |
| **A6** | Funding: a central migration factory is funded by the program; deep refactoring is funded by the owning division/product line with a business case. | If all funding is central, demand for expensive refactors will exceed capacity; prioritization rules tighten. |
| **A7** | Both clouds are strategic, but the organization will designate a primary cloud for the transactional application estate and use the second cloud for defined workload classes, rather than a free-for-all. | Unconstrained dual-cloud placement doubles platform engineering cost and weakens volume discounts. |
| **A8** | Approximate portfolio shape (to be validated by discovery): ~25–30% retire/consolidate candidates, ~15–20% already SaaS or SaaS-replaceable, ~20% vendor COTS, ~35% custom (Java-majority). | Wave sizing, factory capacity, and the savings model scale with these ratios. |
| **A9** | Enterprise agreements/committed-spend deals will be negotiated with both cloud providers; existing software licenses will be reviewed for cloud portability before migration. | License terms can invert the cost case for individual applications — see gap M7. |
| **A10** | Cost reduction is measured on total cost of ownership (infrastructure + licenses + operations + migration amortization), not raw infrastructure spend alone. | Measuring infra-only makes rehost look artificially attractive and hides operating-model savings. |
| **A11** | The organization will invest in cloud skills (training, hiring, partner augmentation) and stand up platform engineering teams for each cloud. | Guardrails-as-code and paved-road patterns assume platform teams exist to build and run them. |

## How to use this register

Each principle, guardrail, and pattern in this repository was written assuming these
hold. If an assumption is invalidated during discovery or program execution, trace
forward from its row here to the sections it names, and update them — don't let a
stale assumption silently keep steering downstream decisions.
