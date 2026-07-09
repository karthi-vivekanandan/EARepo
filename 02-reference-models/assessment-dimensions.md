# Application Assessment Dimensions

The dimensions an application is scored on during Stage-2 disposition scoring (see
[`03-standards-and-guardrails/disposition-framework.md`](../03-standards-and-guardrails/disposition-framework.md)).
Each dimension has a primary data source — scoring should not rely on owner
self-report alone where automated discovery data is available.

| Dimension | What is evaluated | Primary data source |
|---|---|---|
| Business value & lifespan | Criticality to revenue/operations; expected remaining life; division strategy alignment | Owner questionnaire; division strategy |
| Technical fit & health | Stack age, cloud compatibility, containerizability, code health, OS/middleware support status | Discovery tooling; repo scans |
| Data sensitivity & compliance | NPI, PCI, SOX relevance, records-retention, examiner scrutiny level | Data classification; compliance register |
| Interdependencies | Integration count and latency sensitivity; shared databases; batch chains; mainframe adjacency | Dependency mapping from discovery |
| Licensing & contracts | Vendor cloud rights, BYOL viability, contract renewal dates, support attitudes to cloud | Procurement / vendor management |
| Cost profile | Current TCO, utilization (rightsizing headroom), projected cloud TCO per candidate pattern | FinOps baseline model |

## Why data source matters as much as the dimension

A dimension scored from an owner questionnaire alone tends toward optimism bias — most
owners believe their application is more critical and more modern than it is. Wherever
automated discovery data exists (technical fit, interdependencies, cost profile), it
takes precedence over self-report. This is also why Wave 0 (see
[`07-adoption-and-kpis/adoption-path-90-days.md`](../07-adoption-and-kpis/adoption-path-90-days.md))
includes deploying discovery tooling across the estate before disposition scoring
begins at scale — scoring 4,000+ applications from questionnaires alone is neither
fast nor reliable.
