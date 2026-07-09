# Pattern Implementation Guides (P1–P12)

Development-team-facing, copy-and-adapt implementation guides for every pattern in
[`../pattern-catalog.md`](../pattern-catalog.md). Where the catalog says *what* to
build, each guide here says *how* — with before/after comparisons, step-by-step code
(Dockerfiles, Kubernetes manifests, Terraform for both Azure and GCP, pipeline
snippets), a guardrail checklist to clear before shipping, and the pitfalls teams hit
most often applying it.

| Guide | Pattern |
|---|---|
| [`p01-java-appserver-replatform.md`](p01-java-appserver-replatform.md) | Java on app servers → containerized replatform |
| [`p02-spring-boot-containerize.md`](p02-spring-boot-containerize.md) | Spring Boot / modern Java → containerize as-is |
| [`p03-java-batch-jobs.md`](p03-java-batch-jobs.md) | Batch / scheduled jobs → container jobs or event-driven functions |
| [`p04-monolith-strangler-fig.md`](p04-monolith-strangler-fig.md) | Long-life monoliths → strangler fig |
| [`p05-relational-database-managed-service.md`](p05-relational-database-managed-service.md) | Relational databases → managed service first |
| [`p06-integration-esb-mq.md`](p06-integration-esb-mq.md) | Integration / ESB / MQ → API-led + event streaming |
| [`p07-analytics-reporting-data-platform.md`](p07-analytics-reporting-data-platform.md) | Analytics & reporting → cloud data platform |
| [`p08-vendor-cots-saas-repurchase.md`](p08-vendor-cots-saas-repurchase.md) | Vendor COTS with SaaS edition → repurchase |
| [`p09-vendor-cots-cloud-certified-replatform.md`](p09-vendor-cots-cloud-certified-replatform.md) | Vendor COTS, cloud-certified, no SaaS → vendor-supported replatform |
| [`p10-web-frontend-cdn.md`](p10-web-frontend-cdn.md) | Web front ends / portals → managed hosting + CDN |
| [`p11-file-archive-object-storage.md`](p11-file-archive-object-storage.md) | File shares / backup / archive → object storage with lifecycle tiering |
| [`p12-ai-agentic-workloads.md`](p12-ai-agentic-workloads.md) | New AI / agentic workloads → designated platform |

## How to use a guide

Each guide follows the same shape, so once you've read one you know how to navigate
all of them:

1. **When to use this pattern** — the signal that tells you this is the right guide, and where to go instead if it isn't.
2. **Before / after** — what changes structurally, in one table.
3. **Implementation steps** — ordered, with runnable code at each step.
4. **Cloud-specific sections** — Azure and GCP side by side where the target differs.
5. **Guardrail checklist** — what must be true before this ships, cross-referenced to [`../../03-standards-and-guardrails/`](../../03-standards-and-guardrails/README.md).
6. **Common pitfalls** — the mistakes teams actually make applying this pattern, not hypothetical ones.

Code snippets are written to be adapted, not copy-pasted verbatim into production —
replace resource names, IDs, and identity/network specifics with your environment's
actuals, and run them through the guardrail checklist before deploying.

## Adding a new guide

If a new archetype gets added to the pattern catalog (a new `P##`), add a matching
guide here using the six-section shape above, and link it from the table in
[`../pattern-catalog.md`](../pattern-catalog.md).
