# P2 — Spring Boot / Modern Java Services → Containerize As-Is

**Disposition:** Replatform (lightest touch) · **From:** Spring Boot / modern Java
service, possibly already running on VMs · **To:** Same application, containerized,
with platform ingress, secrets, and autoscaling adopted.

This is the easiest pattern in the catalog for a dev team: the application is already
a self-contained runtime with an embedded server. The work is almost entirely
platform adoption, not code change.

## When to use this pattern

- Application is already Spring Boot (or an equivalent embedded-server Java
  framework) — no app-server coupling to remove (if there is, you're actually in P1).
- Currently deployed to a VM via a JAR + systemd unit, or already loosely
  containerized without platform-standard ingress/secrets/autoscaling.

## Before / after

| | Before | After |
|---|---|---|
| Deployment | JAR on a VM, systemd/init script | Container image, Kubernetes Deployment |
| Secrets | Properties file on disk, or VM-level env vars | Kubernetes Secret / cloud secret manager, mounted or injected |
| Scaling | Manual VM resize or VM count | HorizontalPodAutoscaler on CPU/custom metric |
| Ingress | VM's own reverse proxy or load balancer rule | Platform ingress controller / managed load balancer |

## Implementation steps

### 1. Confirm the app is actually stateless

```bash
# Quick check: any local file writes outside /tmp, any in-memory session state
grep -rn "HttpSession\|new File(\|FileOutputStream" src/main/java | grep -v test
```

If found, either externalize (object storage, managed cache) before containerizing,
or flag the app for P1/P4 instead — containerizing a stateful app as-is just moves the
statefulness problem into a scheduler that assumes pods are disposable.

### 2. Dockerfile (multi-stage, so the build tool isn't in the runtime image)

```dockerfile
# Dockerfile
FROM eclipse-temurin:21-jdk-alpine AS build
WORKDIR /src
COPY pom.xml .
COPY src ./src
RUN --mount=type=cache,target=/root/.m2 ./mvnw -q package -DskipTests

FROM eclipse-temurin:21-jre-alpine
RUN addgroup -S app && adduser -S app -G app
USER app
WORKDIR /app
COPY --from=build /src/target/*.jar app.jar
EXPOSE 8080
ENTRYPOINT ["java", "-XX:+UseContainerSupport", "-jar", "/app/app.jar"]
```

### 3. Externalize config the Spring way (already close to done in most Spring Boot apps)

```yaml
# application.yml — confirm secrets are placeholders, never literal values
spring:
  datasource:
    url: ${DATABASE_URL}
    username: ${DATABASE_USER}
  redis:
    host: ${REDIS_HOST}
management:
  endpoints:
    web:
      exposure:
        include: health, info, prometheus   # guardrail G11
```

### 4. Secrets via the platform, not the image

```yaml
# k8s/secret-reference.yaml — reference an existing secret store entry,
# don't bake secrets into a ConfigMap or the image
apiVersion: v1
kind: Secret
metadata:
  name: appid-05678-secrets
type: Opaque
stringData:
  DATABASE_USER: "${DATABASE_USER}"   # populated by the pipeline from Key Vault / Secret Manager, never committed
```

```bash
# Azure: pull from Key Vault into the cluster via CSI driver, don't hardcode
az keyvault secret show --vault-name kv-appid-05678 --name db-password -o tsv

# GCP: reference Secret Manager directly from Cloud Run / GKE workload identity
gcloud secrets versions access latest --secret="appid-05678-db-password"
```

### 5. Deployment with autoscaling

```yaml
# k8s/deployment.yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: appid-05678
  labels: { app-id: "APP-05678", data-class: "internal" }
spec:
  replicas: 2
  selector: { matchLabels: { app: appid-05678 } }
  template:
    metadata: { labels: { app: appid-05678 } }
    spec:
      containers:
        - name: app
          image: registry.example.com/appid-05678:2.3.1
          envFrom:
            - secretRef: { name: appid-05678-secrets }
          resources:
            requests: { cpu: "200m", memory: "384Mi" }
            limits: { cpu: "750m", memory: "768Mi" }
          readinessProbe: { httpGet: { path: /actuator/health/readiness, port: 8080 } }
          livenessProbe: { httpGet: { path: /actuator/health/liveness, port: 8080 } }
---
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: appid-05678
spec:
  scaleTargetRef: { apiVersion: apps/v1, kind: Deployment, name: appid-05678 }
  minReplicas: 2
  maxReplicas: 10
  metrics:
    - type: Resource
      resource: { name: cpu, target: { type: Utilization, averageUtilization: 65 } }
```

### 6. Ingress

```yaml
# k8s/ingress.yaml
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: appid-05678
  annotations:
    cert-manager.io/cluster-issuer: letsencrypt-prod
spec:
  rules:
    - host: appid-05678.internal.example.com
      http:
        paths:
          - path: /
            pathType: Prefix
            backend:
              service: { name: appid-05678, port: { number: 8080 } }
```

## GCP equivalent (Cloud Run — often the better fit for this pattern)

```hcl
resource "google_cloud_run_v2_service" "app" {
  name     = "appid-05678"
  location = "us-central1"

  template {
    scaling {
      min_instance_count = 1
      max_instance_count = 10
    }
    containers {
      image = "gcr.io/project-id/appid-05678:2.3.1"
      env {
        name = "DATABASE_URL"
        value_source {
          secret_key_ref { secret = "appid-05678-db-url", version = "latest" }
        }
      }
      startup_probe {
        http_get { path = "/actuator/health/readiness" }
      }
    }
  }
}
```

Cloud Run is usually the faster path for this pattern specifically because "already
stateless, already self-contained" is exactly what Cloud Run assumes — reserve GKE
for cases needing sidecars or persistent connections.

## Guardrail checklist

- [ ] G3 — mandatory tags/labels; no plaintext secrets in image or ConfigMap
- [ ] G5 — workload identity used for cloud resource access, not static keys
- [ ] G7 — resource requests set; HPA bounds reviewed at 90 days (rightsizing)
- [ ] G11 — `/actuator/health` wired to readiness/liveness; metrics scraped

## Common pitfalls

- **Copying VM-era JVM heap flags straight into the container.** `-Xmx` sized for a
  large VM will get OOM-killed at a smaller container memory limit — size heap as a
  fraction of the container's memory limit, not the old VM's.
- **Forgetting `-XX:+UseContainerSupport`** (default in modern JDKs, but confirm) so
  the JVM respects the container's cgroup limits rather than the node's total memory.
- **Treating "containerized" as "cloud-native."** This pattern intentionally does the
  minimum — if the team starts adding service mesh, event sourcing, or a rewrite while
  "just containerizing," that's scope creep into P4/refactor territory; flag it back
  to the disposition record instead of doing it silently.

## Related

- [`../pattern-catalog.md`](../pattern-catalog.md)
- [`p01-java-appserver-replatform.md`](p01-java-appserver-replatform.md) — use that
  guide instead if there's still app-server coupling to remove
