# P3 — Java Batch / Scheduled Jobs → Container Jobs or Event-Driven Functions

**Disposition:** Replatform · **From:** Cron-triggered or file-watcher-triggered Java
batch jobs, often running on a shared batch server · **To:** Container jobs
(scheduled) or event-driven functions (triggered by a queue/event), triggers replaced
with managed scheduling and messaging.

## When to use this pattern

- The workload runs to completion and exits — it isn't a long-running service (that's
  P1/P2).
- Currently triggered by cron, a file drop, or a shared batch scheduler product.
- Job duration and trigger model determine the exact target: short/event-driven → a
  function; longer-running or resource-heavy → a container job.

## Before / after

| | Before | After |
|---|---|---|
| Trigger | Cron on a batch server; file-watcher polling a shared drive | Managed scheduler (cron expression) or event trigger (queue message, object-storage event) |
| Execution | Long-lived batch server process pool | Ephemeral container job / function invocation, one per run |
| Failure handling | Custom retry logic, email alerts from the batch server | Platform-native retries, dead-letter queue, structured alerting to the SIEM |
| File handoff | Shared NAS / file share polling | Object storage event trigger, or a message referencing the object |

## Implementation steps

### 1. Classify the trigger and pick the target

| Trigger today | Target |
|---|---|
| Fixed schedule (e.g., nightly at 2am) | Kubernetes CronJob / Cloud Scheduler + Cloud Run Job |
| File drop on a shared drive | Object storage event → queue → function or container job |
| Chained batch steps (job B depends on job A's output) | Workflow orchestrator (e.g., a DAG-based scheduler) driving container jobs, not a shell script chaining cron entries |

### 2. Remove the file-polling loop

```java
// Before: polling a shared drive every 60 seconds
while (true) {
    File[] files = watchDir.listFiles();
    for (File f : files) { process(f); }
    Thread.sleep(60_000);
}

// After: triggered once per event, no polling loop at all —
// the platform invokes this method when a new object lands.
public void handleObjectCreated(StorageEvent event) {
    process(event.getObjectPath());
}
```

### 3. Package as a container job (Kubernetes CronJob example)

```dockerfile
# Dockerfile — same shape as P1/P2, no embedded web server needed
FROM eclipse-temurin:21-jre-alpine
RUN addgroup -S app && adduser -S app -G app
USER app
WORKDIR /app
COPY target/batch-job.jar app.jar
ENTRYPOINT ["java", "-jar", "/app/app.jar"]
```

```yaml
# k8s/cronjob.yaml
apiVersion: batch/v1
kind: CronJob
metadata:
  name: appid-09876-nightly-recon
  labels: { app-id: "APP-09876" }
spec:
  schedule: "0 2 * * *"          # nightly at 02:00
  concurrencyPolicy: Forbid       # don't overlap runs — common cause of double-processing bugs
  jobTemplate:
    spec:
      backoffLimit: 2
      template:
        spec:
          restartPolicy: OnFailure
          containers:
            - name: batch-job
              image: registry.example.com/appid-09876-batch:1.4.0
              envFrom:
                - secretRef: { name: appid-09876-secrets }
              resources:
                requests: { cpu: "500m", memory: "1Gi" }
                limits: { cpu: "2", memory: "4Gi" }
```

### 4. Event-driven variant (file-drop replaced by object-storage event → queue → function)

```hcl
# Azure: Blob upload triggers a Function via Event Grid
resource "azurerm_eventgrid_event_subscription" "on_file_arrival" {
  name  = "appid-09876-file-arrival"
  scope = azurerm_storage_account.landing.id

  storage_queue_endpoint {
    storage_account_id = azurerm_storage_account.processing.id
    queue_name          = azurerm_storage_queue.batch_trigger.name
  }

  included_event_types = ["Microsoft.Storage.BlobCreated"]
}
```

```java
// Azure Function triggered by the queue message
@FunctionName("processIncomingFile")
public void run(
    @QueueTrigger(name = "message", queueName = "batch-trigger", connection = "AzureWebJobsStorage")
    String message,
    ExecutionContext context) {

    String blobPath = parseBlobPath(message);
    context.getLogger().info("Processing " + blobPath);
    process(blobPath);
}
```

```hcl
# GCP equivalent: GCS object finalize -> Pub/Sub -> Cloud Function
resource "google_storage_notification" "on_file_arrival" {
  bucket         = google_storage_bucket.landing.name
  topic          = google_pubsub_topic.batch_trigger.id
  event_types    = ["OBJECT_FINALIZE"]
  payload_format = "JSON_API_V1"
}

resource "google_cloudfunctions2_function" "process_file" {
  name     = "process-incoming-file"
  location = "us-central1"

  event_trigger {
    trigger_region = "us-central1"
    event_type     = "google.cloud.pubsub.topic.v1.messagePublished"
    pubsub_topic   = google_pubsub_topic.batch_trigger.id
  }

  build_config {
    runtime     = "java21"
    entry_point = "processIncomingFile"
  }
}
```

### 5. Chained batch steps

Don't reimplement a DAG with shell scripts calling `kubectl create job` in sequence.
Use a workflow orchestrator so retries, dependency ordering, and failure alerting are
handled by the platform, not hand-rolled:

```yaml
# Illustrative Argo Workflows DAG — job B only runs after job A succeeds
apiVersion: argoproj.io/v1alpha1
kind: Workflow
metadata:
  generateName: appid-09876-nightly-
spec:
  entrypoint: nightly-recon
  templates:
    - name: nightly-recon
      dag:
        tasks:
          - name: extract
            template: run-job
            arguments: { parameters: [{ name: job-image, value: "extract:1.0" }] }
          - name: transform
            dependencies: [extract]
            template: run-job
            arguments: { parameters: [{ name: job-image, value: "transform:1.0" }] }
    - name: run-job
      inputs: { parameters: [{ name: job-image }] }
      container:
        image: "registry.example.com/{{inputs.parameters.job-image}}"
```

## Guardrail checklist

- [ ] G3 — mandatory tags on the CronJob/Function resource
- [ ] G4 — disposition record references pattern P3
- [ ] G7 — job resource requests set; a runaway job has a `backoffLimit` and `activeDeadlineSeconds` so it can't consume budget indefinitely
- [ ] G9 — the job and the data it reads/writes stay in the same cloud as the rest of the application family
- [ ] G11 — job completion/failure emits a structured log event to the central stack, not just an email

## Common pitfalls

- **Not setting `concurrencyPolicy`.** A slow-running nightly job plus a
  misconfigured schedule can result in two instances processing the same batch
  concurrently — set `Forbid` or `Replace` explicitly, don't rely on the default.
- **No `activeDeadlineSeconds`.** A hung job that would have been killed by an
  operator watching the batch server console will otherwise run (and cost money)
  indefinitely in the cloud.
- **Re-implementing polling inside the container** ("just to be safe") instead of
  trusting the event trigger — this defeats the entire point of the pattern and
  quietly re-creates the on-prem operating model (see
  [`../anti-patterns.md`](../anti-patterns.md)).

## Related

- [`../pattern-catalog.md`](../pattern-catalog.md)
- [`p01-java-appserver-replatform.md`](p01-java-appserver-replatform.md) — if the batch
  job is actually a long-running service in disguise, it belongs there instead
