variable "application_id" {
  description = "CMDB / disposition register application identifier (guardrail G3 mandatory tag: app-id)."
  type        = string
}

variable "disposition_record_id" {
  description = "Reference to the application's disposition record. Required with no default — guardrail G4: no migration without a disposition record on file."
  type        = string
}

variable "owner" {
  description = "Named application owner (guardrail G3 mandatory tag: owner)."
  type        = string
}

variable "data_classification" {
  description = "Data classification recorded for this application (guardrail R2 / G3 mandatory tag: data-class)."
  type        = string

  validation {
    condition     = contains(["public", "internal", "confidential", "npi", "pci"], var.data_classification)
    error_message = "data_classification must be one of: public, internal, confidential, npi, pci."
  }
}

variable "cost_center" {
  description = "Cost center for FinOps chargeback (guardrail G7 / G3 mandatory tag: cost-center)."
  type        = string
}

variable "environment" {
  description = "Deployment environment (guardrail G3 mandatory tag: environment)."
  type        = string

  validation {
    condition     = contains(["dev", "test", "staging", "prod"], var.environment)
    error_message = "environment must be one of: dev, test, staging, prod."
  }
}

variable "resource_group_name" {
  description = "Single resource group scoping the application and its database together (guardrail G9: one application family, one cloud)."
  type        = string
}

variable "location" {
  description = "Azure region. Restricted to the region allowlist (guardrail R1) at the pipeline policy layer, not in this module."
  type        = string
  default     = "eastus2"
}

variable "aks_cluster_id" {
  description = "ID of the shared landing-zone AKS cluster this workload deploys into (guardrail G1: no standalone infrastructure outside the landing zone)."
  type        = string
}

variable "container_image" {
  description = "Container image reference for the replatformed Java application (built by the pipeline from the WebLogic/WebSphere/JBoss source, per pattern P1)."
  type        = string
}

variable "database_sku_name" {
  description = "Azure Database for PostgreSQL Flexible Server SKU (managed-service-first per guardrail G8)."
  type        = string
  default     = "GP_Standard_D2s_v3"
}
