output "namespace" {
  description = "Kubernetes namespace the application deploys into — consumed by the observability pipeline (guardrail G11)."
  value       = kubernetes_namespace.app.metadata[0].name
}

output "database_fqdn" {
  description = "Managed database endpoint. Never exposed publicly (guardrail G3)."
  value       = azurerm_postgresql_flexible_server.app_db.fqdn
}

output "baseline_tags" {
  description = "The mandatory tag set applied to every resource in this module, for FinOps reconciliation (guardrail G7) and disposition-register cross-checks (guardrail G4)."
  value       = local.baseline_tags
}
