# P1 — Java on Application Servers → Containerized Replatform

**Disposition:** Replatform · **From:** WebLogic / WebSphere / JBoss · **To:** Spring
Boot / Jakarta EE runtime in containers, externalized config, managed database.

This is the highest-volume pattern in the catalog — most of the custom Java estate
lands here. The goal for a development team picking this up: **strip the app-server
coupling, not rewrite the application.**

## When to use this pattern

- Application is custom-built Java, currently deployed as a WAR/EAR to an
  application server.
- Business logic doesn't need to change — this is a packaging and runtime change, not
  a rewrite. If the team is tempted to also redesign the domain model at the same
  time, stop — that's pattern P4 (strangler fig) or a Refactor disposition, not this
  one.
- Disposition record is on file with `pattern: P1` (guardrail G4).

## Before / after

| | Before | After |
|---|---|---|
| Packaging | WAR/EAR deployed to WebLogic/WebSphere/JBoss | Executable JAR, `java -jar`, embedded Tomcat/Undertow |
| Config | `web.xml`, JNDI datasources, server console | Environment variables / mounted config, Spring `application.yml` |
| Scaling | Vertical (bigger VM), manual | Horizontal (more pods), autoscaled |
| Sessions | In-memory, sticky, app-server clustering | Stateless app; sessions in managed Redis/cache if needed |
| Database | JDBC via app-server connection pool | Managed database, connection pool in-app (HikariCP) |

## Implementation steps

### 1. Inventory the app-server coupling

Grep the codebase for what actually ties you to the app server before touching
anything:

```bash
# Proprietary app-server APIs to find and remove
grep -rl "weblogic\.\|com\.ibm\.websphere\.\|org\.jboss\." src/main/java | tee appserver-coupling.txt

# JNDI lookups — these become externalized config or Spring-managed beans
grep -rn "InitialContext\|jndi:" src/main/java
```

Typical findings: JNDI datasource lookups, app-server-specific clustering/session
replication APIs, container-managed security realms, proprietary logging
(`weblogic.logging.*`).

### 2. Replace JNDI datasource with Spring-managed config

```java
// Before: JNDI lookup tied to the app server's configured datasource
Context ctx = new InitialContext();
DataSource ds = (DataSource) ctx.lookup("java:comp/env/jdbc/AppDB");

// After: externalized, environment-driven Spring datasource
// application.yml
// spring:
//   datasource:
//     url: ${DATABASE_URL}
//     username: ${DATABASE_USER}
//     hikari:
//       maximum-pool-size: 10

@Configuration
public class DataSourceConfig {
    @Bean
    @ConfigurationProperties("spring.datasource")
    public DataSource dataSource() {
        return DataSourceBuilder.create().build();
    }
}
```

### 3. Convert WAR to an executable Spring Boot JAR

```xml
<!-- pom.xml -->
<parent>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-parent</artifactId>
    <version>3.3.0</version>
</parent>

<dependencies>
    <dependency>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-web</artifactId>
    </dependency>
    <dependency>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-actuator</artifactId> <!-- health probes, guardrail G11 -->
    </dependency>
</dependencies>

<build>
    <plugins>
        <plugin>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-maven-plugin</artifactId>
        </plugin>
    </plugins>
</build>
```

If a full Spring Boot migration is too large a first step, `spring-boot-starter-web`
with embedded Tomcat can host the existing servlets largely unchanged — treat the
app-server API removal (step 1) as the mandatory part, not the framework migration.

### 4. Containerize

```dockerfile
# Dockerfile
FROM eclipse-temurin:21-jre-alpine

# Guardrail G5: no local/shared accounts — run as non-root
RUN addgroup -S app && adduser -S app -G app
USER app

WORKDIR /app
COPY target/app.jar app.jar

# Guardrail G11: golden signals — expose actuator on a separate port if needed
EXPOSE 8080

ENTRYPOINT ["java", "-jar", "/app/app.jar"]
```

```yaml
# .dockerignore
target/*.war
*.log
.git
```

### 5. Externalize remaining config as a Kubernetes ConfigMap/Secret

```yaml
# k8s/deployment.yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: appid-01234
  labels:
    app-id: "APP-01234"        # guardrail G3 mandatory tag
    data-class: "internal"
spec:
  replicas: 2
  selector:
    matchLabels: { app: appid-01234 }
  template:
    metadata:
      labels: { app: appid-01234 }
    spec:
      containers:
        - name: app
          image: registry.example.com/appid-01234:1.0.0
          envFrom:
            - configMapRef: { name: appid-01234-config }
            - secretRef: { name: appid-01234-secrets }
          ports:
            - containerPort: 8080
          readinessProbe:
            httpGet: { path: /actuator/health/readiness, port: 8080 }
          livenessProbe:
            httpGet: { path: /actuator/health/liveness, port: 8080 }
          resources:
            requests: { cpu: "250m", memory: "512Mi" }
            limits: { cpu: "1", memory: "1Gi" }
```

### 6. Provision the managed database and platform infrastructure

Use the reference Terraform module as your starting point rather than writing this
from scratch:
[`08-policy-as-code/terraform-stubs/pattern-p1-java-appserver-replatform/`](../../08-policy-as-code/terraform-stubs/pattern-p1-java-appserver-replatform/README.md).
It already wires in the G3/G5/G7/G9 guardrail arguments (mandatory tags, no public
database endpoint, Entra ID auth instead of a password, single resource group).

```hcl
# minimal usage of the module stub
module "app_01234" {
  source = "../../08-policy-as-code/terraform-stubs/pattern-p1-java-appserver-replatform"

  application_id         = "APP-01234"
  disposition_record_id  = "DISP-2026-0113"
  owner                  = "jane.doe@example.com"
  data_classification    = "internal"
  cost_center            = "CC-4471"
  environment            = "prod"
  resource_group_name    = "rg-appid-01234-prod"
  aks_cluster_id         = data.azurerm_kubernetes_cluster.shared.id
  container_image        = "registry.example.com/appid-01234:1.0.0"
}
```

### 7. Wire the pipeline gate

```yaml
# .github/workflows/deploy.yml (excerpt)
- name: Guardrail check — disposition record + pattern reference (G4)
  run: |
    curl -sf "$DISPOSITION_REGISTRY_URL/apps/APP-01234" \
      | jq -e '.pattern == "P1" and .disposition == "replatform"'

- name: OPA policy check (G3, G13)
  run: opa eval --input plan-summary.json --data 08-policy-as-code/opa/ \
       "data.guardrails.g3.allow" --fail-defined
```

## GCP equivalent

Same application container, different target services:

```hcl
resource "google_cloud_run_v2_service" "app" {
  name     = "appid-01234"
  location = "us-central1"

  template {
    containers {
      image = "gcr.io/project-id/appid-01234:1.0.0"
      env {
        name  = "DATABASE_URL"
        value = google_sql_database_instance.app_db.connection_name
      }
    }
  }
  labels = {
    app-id    = "APP-01234"
    data-class = "internal"
  }
}

resource "google_sql_database_instance" "app_db" {
  name             = "psql-appid-01234"
  database_version = "POSTGRES_16"
  settings {
    tier = "db-custom-2-8192"
    ip_configuration {
      ipv4_enabled = false   # guardrail G3: no public endpoint
    }
  }
}
```

Use GKE instead of Cloud Run if the app needs sidecars, custom networking, or
long-running connections that don't fit Cloud Run's request model.

## Guardrail checklist before this ships

- [ ] G3 — mandatory tags present, no public database endpoint, encryption in transit
- [ ] G4 — disposition record exists and references `P1`
- [ ] G5 — federated identity to the database, container runs as non-root
- [ ] G7 — resource requests/limits set (rightsizing input), cost-center tag present
- [ ] G9 — app + database in one resource group / one cloud
- [ ] G11 — readiness/liveness probes wired, logs shipped to the central stack

## Common pitfalls

- **Leaving sticky sessions in place.** If the app relied on app-server session
  replication, moving to multiple stateless pods without externalizing session state
  (managed Redis, or making the app truly stateless) causes intermittent login/session
  loss under load — test this explicitly, don't assume it away.
- **Re-creating the app server's thread pool tuning as JVM flags and calling it done.**
  The point of this pattern is to also drop the operational baggage (manual restarts,
  console-based config) — see the anti-pattern "re-creating the on-prem operating
  model in cloud" in [`../anti-patterns.md`](../anti-patterns.md).
- **Skipping the connection pool sizing conversation.** A managed database has
  connection limits; `replicas × maximum-pool-size` across all pods must stay under
  it — size this before the first load test, not after an incident.

## Related

- [`../pattern-catalog.md`](../pattern-catalog.md) — where P1 sits among the other patterns
- [`../../03-standards-and-guardrails/guardrail-catalog-technology-cost.md`](../../03-standards-and-guardrails/guardrail-catalog-technology-cost.md)
- [`../../08-policy-as-code/terraform-stubs/pattern-p1-java-appserver-replatform/`](../../08-policy-as-code/terraform-stubs/pattern-p1-java-appserver-replatform/README.md)
