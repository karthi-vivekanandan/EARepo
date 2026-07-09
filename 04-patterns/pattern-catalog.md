# Migration Pattern Catalog (P1–P12)

Patterns are the unit of reuse. Each pattern ships with reference architecture,
infrastructure-as-code modules, pipeline templates, and a pre-approved security
configuration. The catalog below reflects a Java-majority custom application estate;
extend it as new archetypes surface.

| ID | Application archetype | Pattern | Azure target | GCP target |
|---|---|---|---|---|
| **P1** | Java on application servers (WebLogic / WebSphere / JBoss) | Replatform: strip proprietary app-server APIs, repackage as Spring Boot / Jakarta EE runtime in containers; externalize config; managed database | AKS, App Service | GKE, Cloud Run |
| **P2** | Spring Boot / modern Java services | Containerize as-is; adopt platform ingress, secrets, autoscaling | AKS, Container Apps | GKE, Cloud Run |
| **P3** | Java batch / scheduled jobs | Re-platform to container jobs or event-driven functions; replace cron/file triggers with events and queues | AKS CronJobs, Functions | Cloud Run jobs, Cloud Functions |
| **P4** | Monoliths with long life (Invest class) | Strangler fig: carve high-change capabilities into services behind an API facade; retire the core incrementally | AKS + API Management | GKE + Apigee |
| **P5** | Relational databases (Oracle / DB2 / SQL Server) | Managed-service first: migrate to managed PostgreSQL where feasible (license escape); otherwise like-for-like managed edition | Azure SQL MI, PG Flexible Server | Cloud SQL, AlloyDB |
| **P6** | Integration / ESB / MQ estates | API-led + event streaming; replace point-to-point file transfer with managed messaging | Event Hubs, Service Bus, APIM | Pub/Sub, Apigee |
| **P7** | Analytics, reporting, risk & finance data | Re-architect onto cloud data platform; retire on-prem warehouse appliances | Fabric / Synapse (if Azure-placed) | BigQuery, Dataflow, Vertex AI (default) |
| **P8** | Vendor COTS with SaaS edition | Repurchase: vendor SaaS + TPRM assessment + data migration | — | — |
| **P9** | Vendor COTS, cloud-certified, no SaaS | Vendor-supported replatform on IaaS/managed middleware at a contract or refresh event (justified exception to the no-rehost stance when vendor support requires VMs) | Azure VMs + managed add-ons | GCE + managed add-ons |
| **P10** | Web front ends / portals / static content | Replatform to managed web hosting + CDN; decouple from app servers | Static Web Apps, Front Door | Cloud Run, Cloud CDN |
| **P11** | File shares, backup, archive | Retire tape/NAS to cloud object storage with lifecycle tiering; immutable storage for records retention | Blob + immutability | GCS + retention lock |
| **P12** | New AI / agentic workloads | Build cloud-native on the designated AI platform; governed via the same guardrails plus model-risk management | Azure OpenAI / AI Foundry | Vertex AI |

See [`ai-and-agentic-workloads.md`](ai-and-agentic-workloads.md) for the expanded
position behind P12.

## How patterns map back to dispositions

| Disposition | Patterns |
|---|---|
| Replatform | P1, P2, P3, P5, P10, P11 |
| Refactor / Re-architect | P4, P6, P7 |
| Repurchase | P8 |
| Rehost (exception only) | P9 (vendor-forced case) |
| New build | P12 |

## Reference implementation stubs

A worked, illustrative Terraform stub for P1 (Java-on-app-server replatform) is in
[`08-policy-as-code/terraform-stubs/pattern-p1-java-appserver-replatform/`](../08-policy-as-code/terraform-stubs/pattern-p1-java-appserver-replatform/).
