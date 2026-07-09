# Gaps in the Program Brief — and Recommended Positions

The following material questions are not answered by a typical program brief at this
stage. For each, a recommended assumption, guardrail, or constraint is proposed so the
program can move without waiting for perfect information.

| # | Missing element | Recommended position |
|---|---|---|
| **M1** | Data-center exit deadlines: lease events, hardware refresh cliffs, contract expiries are unstated. | Constraint: program office to publish a dated DC exit schedule within 60 days. Until then, assume a 4-year horizon (A2). Hard cliffs, if any, unlock the rehost exception for affected apps only. |
| **M2** | Core banking / mainframe: the largest cost and risk item in most regional banks is not mentioned. | Assumption A3: out of scope this phase, dispositioned as Retain-with-revisit. Constraint: a separate core-modernization study reports to the Council within 12 months; cloud adjacency (data extracts to the analytics platform) is in scope now. |
| **M3** | Inventory quality: no statement of CMDB accuracy or discovery tooling. | Guardrail: no wave planning from unverified inventory. Wave 0 deploys automated discovery (dependency + utilization) across the estate; CMDB is uplifted as a program deliverable. |
| **M4** | Target operating model: who runs cloud platforms, SRE model, division vs. central responsibilities. | Assumption A11 + constraint: platform engineering teams per cloud and a cloud operations model are stood up in Wave 0; migrations do not scale until the model exists. |
| **M5** | Funding model: central vs. division funding, benefits recognition, chargeback. | Assumption A6 (central factory, division-funded refactors). Guardrail: showback from day one, chargeback within 18 months; savings recognized only on decommission evidence (G12). |
| **M6** | Data strategy: classification standard, analytics platform ownership, cross-cloud data flows. | Constraint: enterprise data classification standard ratified before wave 1 (precondition to R2/G4). Recommended position: one designated cloud analytics platform (see placement model); cross-cloud data movement only via governed channels. |
| **M7** | Software licensing exposure: legacy database and middleware licenses can invert per-app cloud economics. | Guardrail: license review is a mandatory field in the disposition record; PostgreSQL-first for database replatforms (P5) to create a structural license escape; no migration of legacy-licensed workloads without a licensing position. |
| **M8** | Network and connectivity: hybrid link sizing, DC-to-cloud latency budgets during the (long) hybrid period. | Constraint: hybrid connectivity architecture (redundant dedicated interconnects, DNS, firewalls) delivered in Wave 0; latency-coupled dependency groups migrate together (see anti-patterns). |
| **M9** | Security operating model: SOC coverage of two clouds, incident response across hybrid estate. | Constraint: single SIEM/SOAR stack ingesting both clouds (G11/R6) before wave 1; cloud incident-response runbooks exercised in the pilot wave. |
| **M10** | Exit strategy and concentration risk expectations from regulators. | Guardrail R3/R8 adopted as written: documented, examiner-ready exit strategy per cloud and annual concentration-risk review at the Council. |
| **M11** | Skills and change management: the portfolio implies hundreds of teams changing how they work. | Constraint: role-based cloud training curriculum and a partner-augmentation strategy funded as a program line item; paved-road patterns double as the training syllabus. |
| **M12** | Baseline for the savings claim: no current TCO baseline is referenced. | Constraint: FinOps baseline (per-app TCO: infra + licenses + ops) captured in Wave 0. Without it, the program cannot prove cost reduction — the stated objective — to the board or examiners. |

## Why gaps get a recommended position, not just a flag

Flagging a gap without proposing a position invites the program to stall waiting for
someone else to resolve it. Every row above pairs the gap with a position the program
can adopt provisionally — and a named trigger (a study, a schedule, a baseline) for
revisiting it once better information exists.
