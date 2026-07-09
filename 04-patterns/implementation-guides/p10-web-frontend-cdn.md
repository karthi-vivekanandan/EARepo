# P10 — Web Front Ends / Portals / Static Content → Managed Hosting + CDN

**Disposition:** Replatform · **From:** Web front end served by the same application
server as the backend, or a separate on-prem web server · **To:** Managed static web
hosting or a serverless web runtime, fronted by a CDN, decoupled from the application
server entirely.

## When to use this pattern

- The workload is primarily a front end: static assets (HTML/CSS/JS), a
  server-side-rendered portal, or a single-page application calling APIs — not the
  API/backend itself (that's P1/P2/P6).
- Currently coupled to the same app-server deployment as the backend (e.g., JSPs
  served from the same WebLogic instance) — decoupling the front end is usually a
  prerequisite for replatforming the backend cleanly under P1.

## Before / after

| | Before | After |
|---|---|---|
| Hosting | Same app server as the backend, or a dedicated on-prem web server | Managed static hosting / edge functions |
| Caching | None, or a hand-rolled reverse-proxy cache | CDN with cache rules per route |
| Deployment | Redeploy the whole app-server WAR for a front-end-only change | Independent front-end deployment pipeline |
| API calls | Same-origin calls into the app server | Calls to the API gateway/facade (see P6) over HTTPS, CORS-configured |

## Implementation steps

### 1. Decouple the front end from the backend deployment first

```bash
# If front-end assets are currently bundled inside the same WAR as backend code,
# extract them into their own build/deploy pipeline before doing anything else.
mkdir frontend-app && cp -r src/main/webapp/* frontend-app/
```

### 2. Build as a standard static/SPA project, calling the API through the published contract

```javascript
// frontend/src/api/client.js — calls the API facade/gateway (see P6), not the app server directly
const API_BASE = import.meta.env.VITE_API_BASE_URL; // set per environment, never hardcoded

export async function getCustomer(id) {
  const response = await fetch(`${API_BASE}/customer/${id}`, {
    headers: { Authorization: `Bearer ${getAccessToken()}` },
  });
  if (!response.ok) throw new Error(`API error: ${response.status}`);
  return response.json();
}
```

### 3. Azure — Static Web Apps + Front Door

```hcl
resource "azurerm_static_web_app" "portal" {
  name                = "appid-22334-portal"
  resource_group_name = var.resource_group_name
  location            = "eastus2"
  sku_tier            = "Standard"

  app_settings = {
    API_BASE_URL = "https://api.internal.example.com/appid-22334"
  }
}

resource "azurerm_cdn_frontdoor_route" "portal_route" {
  name                          = "appid-22334-route"
  cdn_frontdoor_endpoint_id     = azurerm_cdn_frontdoor_endpoint.main.id
  cdn_frontdoor_origin_group_id = azurerm_cdn_frontdoor_origin_group.portal.id

  cache {
    query_string_caching_behavior = "IgnoreQueryString"
    compression_enabled           = true
  }
}
```

```yaml
# staticwebapp.config.json — routing + security headers, not left to defaults
{
  "routes": [
    { "route": "/api/*", "allowedRoles": ["authenticated"] }
  ],
  "globalHeaders": {
    "Content-Security-Policy": "default-src 'self'; connect-src 'self' https://api.internal.example.com",
    "Strict-Transport-Security": "max-age=31536000; includeSubDomains"
  }
}
```

### 4. GCP — Cloud Run (SSR) or GCS + Cloud CDN (static)

```hcl
# Static SPA build served from GCS behind Cloud CDN
resource "google_storage_bucket" "portal" {
  name     = "appid-22334-portal"
  location = "US"
  uniform_bucket_level_access = true
  website {
    main_page_suffix = "index.html"
    not_found_page   = "index.html"   # SPA routing fallback
  }
}

resource "google_compute_backend_bucket" "portal_backend" {
  name        = "appid-22334-backend"
  bucket_name = google_storage_bucket.portal.name
  enable_cdn  = true
  cdn_policy {
    cache_mode  = "CACHE_ALL_STATIC"
    default_ttl = 3600
  }
}
```

```hcl
# Server-side-rendered portal: Cloud Run instead
resource "google_cloud_run_v2_service" "portal_ssr" {
  name     = "appid-22334-portal"
  location = "us-central1"

  template {
    containers {
      image = "gcr.io/project-id/appid-22334-portal:1.0.0"
      env {
        name  = "API_BASE_URL"
        value = "https://api.internal.example.com/appid-22334"
      }
    }
  }
}
```

### 5. CI/CD — independent front-end deploy pipeline

```yaml
# .github/workflows/deploy-frontend.yml (excerpt)
on:
  push:
    paths: ["frontend/**"]     # front end deploys independently of backend changes

jobs:
  deploy:
    steps:
      - run: npm ci && npm run build
        working-directory: frontend
      - name: Deploy to Static Web Apps
        uses: Azure/static-web-apps-deploy@v1
        with:
          app_location: "frontend/dist"
```

### 6. CORS on the API side (a step teams frequently forget until the first deploy fails)

```java
// Backend (API facade / gateway layer) — allow only the known front-end origins,
// never a wildcard for an authenticated API
@Configuration
public class CorsConfig implements WebMvcConfigurer {
    @Override
    public void addCorsMappings(CorsRegistry registry) {
        registry.addMapping("/api/**")
            .allowedOrigins("https://portal.internal.example.com")
            .allowedMethods("GET", "POST", "PUT", "DELETE")
            .allowCredentials(true);
    }
}
```

## Guardrail checklist

- [ ] G3 — CDN/hosting resource tagged; security headers (CSP, HSTS) set explicitly,
      not left as platform defaults
- [ ] G9 — front end calls the API within the same application family's cloud, through
      the governed API gateway, not a direct backend call from a different cloud
- [ ] G11 — front-end error tracking and page-load metrics wired to the standard
      observability stack, not a separate ad-hoc tool

## Common pitfalls

- **CORS misconfigured with a wildcard origin** on an authenticated API — this defeats
  the purpose of CORS entirely; always list explicit allowed origins.
- **No SPA-routing fallback configured on the static host** — deep-linking to a
  client-side route (e.g., `/customers/123`) returns a 404 from the storage layer
  unless the `not_found_page`/fallback rule is set (see the GCS example above).
- **Bundling API base URLs into the build** instead of injecting per-environment —
  this forces a full rebuild for what should be a config change between dev/staging/prod.

## Related

- [`../pattern-catalog.md`](../pattern-catalog.md)
- [`p06-integration-esb-mq.md`](p06-integration-esb-mq.md) — the API gateway/facade this front end calls through
- [`p01-java-appserver-replatform.md`](p01-java-appserver-replatform.md) — decoupling the front end is usually done alongside this
