locals {
  # Guardrail G3: mandatory tag set applied to every resource in this module.
  baseline_tags = {
    "app-id"      = var.application_id
    "owner"       = var.owner
    "data-class"  = var.data_classification
    "cost-center" = var.cost_center
    "environment" = var.environment
    "disposition" = var.disposition_record_id
    "pattern"     = "P1-java-appserver-replatform"
  }
}

# --- Containerized application (pattern P1: strip proprietary app-server APIs,
#     repackage as Spring Boot / Jakarta EE runtime in containers, externalize config)
resource "kubernetes_namespace" "app" {
  metadata {
    name   = "app-${var.application_id}"
    labels = local.baseline_tags
  }
}

resource "kubernetes_deployment" "app" {
  metadata {
    name      = var.application_id
    namespace = kubernetes_namespace.app.metadata[0].name
    labels    = local.baseline_tags
  }

  spec {
    replicas = 2 # replaces static on-prem sizing; rightsizing reviewed per guardrail G7

    selector {
      match_labels = { app = var.application_id }
    }

    template {
      metadata {
        labels = { app = var.application_id }
      }

      spec {
        container {
          name  = "app"
          image = var.container_image

          # Config externalized rather than baked into the image — pattern P1 requirement.
          env_from {
            config_map_ref {
              name = kubernetes_config_map.app_config.metadata[0].name
            }
          }
        }
      }
    }
  }
}

resource "kubernetes_config_map" "app_config" {
  metadata {
    name      = "${var.application_id}-config"
    namespace = kubernetes_namespace.app.metadata[0].name
  }

  data = {
    DATABASE_HOST = azurerm_postgresql_flexible_server.app_db.fqdn
  }
}

# --- Managed database (pattern P1 / P5: managed-service-first, license escape to
#     PostgreSQL where feasible — guardrail G8)
resource "azurerm_postgresql_flexible_server" "app_db" {
  name                = "psql-${var.application_id}"
  resource_group_name = var.resource_group_name
  location            = var.location
  sku_name            = var.database_sku_name
  version             = "16"

  # Guardrail G5: federated identity, no shared/local accounts — no admin password
  # variable exists on this resource; authentication is via Entra ID / workload identity.
  authentication {
    active_directory_auth_enabled = true
    password_auth_enabled         = false
  }

  # Guardrail G3: no public endpoints on data services.
  public_network_access_enabled = false

  storage_mb = 32768
  tags       = local.baseline_tags
}

resource "azurerm_postgresql_flexible_server_configuration" "encryption" {
  name      = "ssl_enforcement"
  server_id = azurerm_postgresql_flexible_server.app_db.id
  value     = "on" # Guardrail G3: encryption in transit.
}
