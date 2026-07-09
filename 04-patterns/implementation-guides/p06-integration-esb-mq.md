# P6 — Integration / ESB / MQ Estates → API-Led + Event Streaming

**Disposition:** Refactor / Re-architect · **From:** Point-to-point file transfers,
a shared ESB, or an on-prem MQ cluster · **To:** Managed API gateway for
request/response integration, managed event streaming/messaging for asynchronous
integration.

## When to use this pattern

- The workload is integration middleware itself, not an application with a database
  — e.g., an ESB routing messages between systems, an MQ cluster, a scheduled
  file-transfer job connecting two systems.
- Also the pattern behind the API facade in [`p04-monolith-strangler-fig.md`](p04-monolith-strangler-fig.md)
  and the API layer described in the core-banking hollowing approach (see
  [`../../03-standards-and-guardrails/disposition-framework.md`](../../03-standards-and-guardrails/disposition-framework.md)).

## Before / after

| | Before | After |
|---|---|---|
| Request/response integration | Point-to-point calls, or ESB routing rules | Managed API gateway, published contract per API |
| Asynchronous integration | On-prem MQ cluster, custom queue management | Managed messaging (event hub / pub-sub) |
| File-based handoff | Scheduled file transfer, polling for arrival | Event-driven — object storage event or a message referencing the artifact |
| Contract visibility | Buried in ESB routing config | Explicit, versioned API/event schema, discoverable in a catalog |

## Implementation steps

### 1. Inventory existing integrations before building anything new

```bash
# Extract routing rules from the ESB config to build the "what talks to what" map
# (illustrative — actual extraction depends on your ESB product's config format)
grep -A2 "<route" esb-config/*.xml | grep -E "from uri|to uri"
```

Build this into a simple table before designing the target — teams that skip this
step routinely miss a consumer that only shows up in production traffic, not in
documentation.

### 2. Request/response integration → managed API gateway

```hcl
# Azure API Management — publish a stable contract in front of a backend
# that may itself still be migrating (this is also how the strangler-fig
# facade in P4 gets built)
resource "azurerm_api_management_api" "customer_api" {
  name                = "customer-api"
  resource_group_name = var.resource_group_name
  api_management_name = azurerm_api_management.apim.name
  revision            = "1"
  path                = "customer"
  protocols           = ["https"]

  import {
    content_format = "openapi"
    content_value  = file("${path.module}/openapi/customer-api.yaml")
  }
}

resource "azurerm_api_management_backend" "customer_backend" {
  name                = "customer-backend"
  resource_group_name = var.resource_group_name
  api_management_name = azurerm_api_management.apim.name
  protocol            = "http"
  url                 = "https://customer-svc.internal.example.com"
}
```

```hcl
# GCP equivalent — Apigee proxy in front of the same kind of backend
resource "google_apigee_api_product" "customer_api" {
  name         = "customer-api"
  display_name = "Customer API"
  org_id       = var.apigee_org_id
  approval_type = "auto"
}
```

### 3. Asynchronous integration → managed messaging

```java
// Before: point-to-point call, or a message dropped onto a shared on-prem MQ queue
mqQueueSender.send(session.createTextMessage(payload));

// After: publish to a managed event hub / topic, contract-first
@Service
public class OrderEventPublisher {
    private final EventHubProducerClient producer;

    public void publish(OrderCreatedEvent event) {
        EventData eventData = new EventData(objectMapper.writeValueAsBytes(event));
        eventData.getProperties().put("event-type", "order.created.v1");
        producer.send(List.of(eventData));
    }
}
```

```hcl
# Azure Event Hubs
resource "azurerm_eventhub" "order_events" {
  name                = "order-events"
  resource_group_name = var.resource_group_name
  namespace_name      = azurerm_eventhub_namespace.main.name
  partition_count     = 4
  message_retention   = 7
}
```

```hcl
# GCP Pub/Sub
resource "google_pubsub_topic" "order_events" {
  name = "order-events"
}

resource "google_pubsub_subscription" "order_events_sub" {
  name  = "order-events-billing-sub"
  topic = google_pubsub_topic.order_events.id

  dead_letter_policy {
    dead_letter_topic     = google_pubsub_topic.order_events_dlq.id
    max_delivery_attempts = 5
  }
}
```

### 4. File-based handoffs → event-driven (same approach as P3's file-drop replacement)

Point-to-point scheduled file transfers between two systems are one of the most common
things an ESB inventory turns up. Replace with the event-driven pattern in
[`p03-java-batch-jobs.md`](p03-java-batch-jobs.md#4-event-driven-variant-file-drop-replaced-by-object-storage-event--queue--function)
rather than re-implementing a scheduled transfer job against cloud storage.

### 5. Publish the contract, don't just build the pipe

```yaml
# openapi/customer-api.yaml (excerpt) — the published, versioned contract
openapi: 3.0.3
info:
  title: Customer API
  version: 1.0.0
paths:
  /customers/{id}:
    get:
      responses:
        '200':
          content:
            application/json:
              schema:
                $ref: '#/components/schemas/Customer'
```

A schema registry entry (for events) or an OpenAPI spec (for APIs) checked into
version control next to the integration code is what makes this pattern "API-led"
rather than just "a different transport for the same undocumented coupling."

## Guardrail checklist

- [ ] G9 — cross-cloud integration only via these governed APIs/events — no ad-hoc
      database links or direct point-to-point calls reappear as a shortcut
- [ ] G3 — API gateway and messaging resources tagged; no public endpoint on the
      messaging backend itself (only through the gateway/API layer where intended)
- [ ] AP10 (principle) — analytical data crossing clouds does so as a governed data
      product, referenced from [`../../02-reference-models/placement-decision-model.md`](../../02-reference-models/placement-decision-model.md)
- [ ] Every new/migrated integration has a published, versioned contract (OpenAPI spec
      or event schema) checked into version control

## Common pitfalls

- **Migrating the ESB's routing logic 1:1 instead of simplifying it.** ESB routing
  rules accumulate special cases over years; lifting them unchanged into a new
  platform just relocates the complexity. Use the migration as the forcing function to
  question routing rules nobody can explain anymore.
- **No dead-letter handling.** On-prem MQ setups often have implicit retry/park
  behavior operators handled manually; a managed queue needs this configured
  explicitly (see the Pub/Sub dead-letter example above) or failed messages vanish
  silently.
- **Building a new point-to-point integration "temporarily"** instead of going through
  the gateway/messaging layer — this is exactly the anti-pattern the guardrail catalog
  blocks (see [`../anti-patterns.md`](../anti-patterns.md)), and temporary integrations
  are the ones that outlive every other part of the migration.

## Related

- [`../pattern-catalog.md`](../pattern-catalog.md)
- [`p04-monolith-strangler-fig.md`](p04-monolith-strangler-fig.md) — the API facade
  there is built using this pattern
- [`p03-java-batch-jobs.md`](p03-java-batch-jobs.md) — file-drop trigger replacement
