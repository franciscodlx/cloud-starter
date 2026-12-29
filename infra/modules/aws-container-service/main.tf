locals {
  full_name = "${var.name}-${var.environment}"
  tags = merge(var.tags, {
    service     = var.name
    environment = var.environment
    managed-by  = "opentofu"
  })
  azs_count     = var.high_availability ? 3 : 2
  https_enabled = var.certificate_arn != null
  error_budget  = 1 - var.slo_availability_target
  cpu_units     = var.cpu * 1024
  memory_mb     = var.memory_gb * 1024
  otel_sidecar  = "otel-collector"
  app_container = "app"
}

data "aws_region" "current" {}

data "aws_availability_zones" "available" {
  #checkov:skip=CKV_AWS_394:Solo se usan las primeras 2 o 3 zonas (slice en network.tf).
  state = "available"
}

check "memory_matches_cpu" {
  assert {
    condition     = var.memory_gb == var.cpu * 2
    error_message = "memory_gb debe ser 2x cpu para mantener paridad con Azure Container Apps."
  }
}

check "https_in_prod" {
  assert {
    condition     = var.environment != "prod" || local.https_enabled
    error_message = "En prod el ALB debe servir HTTPS (define certificate_arn)."
  }
}
