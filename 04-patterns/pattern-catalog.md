# Migration Pattern Catalog (P1–P12)

Patterns are the unit of reuse. Each pattern ships with reference architecture,
infrastructure-as-code modules, pipeline templates, and a pre-approved security
configuration. The catalog below reflects a Java-majority custom application estate;
extend it as new archetypes surface.

| ID | Application archetype | Pattern | Azure target | GCP target | Implementation guide |
|---|---|---|---|---|---|
| **P1** | Java on application servers (WebLogic / WebSphere / JBoss) | Replatform: strip proprietary app-server APIs, repackage as Spring Boot / Jakarta EE runtime in containers; externalize config; managed database | AKS, App Service | GKE, Cloud Run | [Guide](implementation-guides/p01-java-appserver-replatform.md) |
| **P2** | Spring Boot / modern Java services | Containerize as-is; adopt platform ingress, secrets, autoscaling | AKS, Container Apps | GKE, Cloud Run | [Guide](implementation-guides/p02-spring-boot-containerize.md) |
| **P3** | Java batch / scheduled jobs | Re-platform to container jobs or event-driven functions; replace cron/file triggers with events and queues | AKS CronJobs, Functions | Cloud Run jobs, Cloud Functions | [Guide](implementation-guides/p03-java-batch-jobs.md) |
| **P4** | Monoliths with long life (Invest class) | Strangler fig: carve high-change capabilities into services behind an API facade; retire the core incrementally | AKS + API Management | GKE + Apigee | [Guide](implementation-guides/p04-monolith-strangler-fig.md) |
| **P5** | Relational databases (Oracle / DB2 / SQL Server) | Managed-service first: migrate to managed PostgreSQL where feasible (license escape); otherwise like-for-like managed edition | Azure SQL MI, PG Flexible Server | Cloud SQL, AlloyDB | [Guide](implementation-guides/p05-relational-database-managed-service.md) |
| **P6** | Integration / ESB / MQ estates | API-led + event streaming; replace point-to-point file transfer with managed messaging | Event Hubs, Service Bus, APIM | Pub/Sub, Apigee | [Guide](implementation-guides/p06-integration-esb-mq.md) |
| **P7** | Analytics, reporting, risk & finance data | Re-architect onto cloud data platform; retire on-prem warehouse appliances | Fabric / Synapse (if Azure-placed) | BigQuery, Dataflow, Vertex AI (default) | [Guide](implementation-guides/p07-analytics-reporting-data-platform.md) |
| **P8** | Vendor COTS with SaaS edition | Repurchase: vendor SaaS + TPRM assessment + data migration | — | — | [Guide](implementation-guides/p08-vendor-cots-saas-repurchase.md) |
| **P9** | Vendor COTS, cloud-certified, no SaaS | Vendor-supported replatform on IaaS/managed middleware at a contract or refresh event (justified exception to the no-rehost stance when vendor support requires VMs) | Azure VMs + managed add-ons | GCE + managed add-ons | [Guide](implementation-guides/p09-vendor-cots-cloud-certified-replatform.md) |
| **P10** | Web front ends / portals / static content | Replatform to managed web hosting + CDN; decouple from app servers | Static Web Apps, Front Door | Cloud Run, Cloud CDN | [Guide](implementation-guides/p10-web-frontend-cdn.md) |
| **P11** | File shares, backup, archive | Retire tape/NAS to cloud object storage with lifecycle tiering; immutable storage for records retention | Blob + immutability | GCS + retention lock | [Guide](implementation-guides/p11-file-archive-object-storage.md) |
| **P12** | New AI / agentic workloads | Build cloud-native on the designated AI platform; governed via the same guardrails plus model-risk management | Azure OpenAI / AI Foundry | Vertex AI | [Guide](implementation-guides/p12-ai-agentic-workloads.md) |

See [`ai-and-agentic-workloads.md`](ai-and-agentic-workloads.md) for the expanded
position behind P12, and [`implementation-guides/`](implementation-guides/) for a
full development-team walkthrough of every pattern — when to use it, before/after,
step-by-step code snippets for both clouds, a guardrail checklist, and common
pitfalls.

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
