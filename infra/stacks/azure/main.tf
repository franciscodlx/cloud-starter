module "service" {
  source = "../../modules/azure-container-service"

  name               = "cloud-starter"
  environment        = var.environment
  location           = var.location
  image              = var.image
  acr_id             = var.acr_id
  acr_login_server   = var.acr_login_server
  cpu                = var.sizing.cpu
  memory_gb          = var.sizing.memory_gb
  min_replicas       = var.sizing.min_replicas
  max_replicas       = var.sizing.max_replicas
  high_availability  = var.sizing.high_availability
  alert_emails       = var.alert_emails
  log_retention_days = var.log_retention_days

  app_environment = {
    LOG_LEVEL = var.environment == "prod" ? "info" : "debug"
  }

  tags = {
    project    = "cloud-starter"
    repository = var.repository
  }
}

output "service_url" {
  value = module.service.service_url
}

output "log_query_hint" {
  value = module.service.log_query_hint
}

output "alerting_target" {
  value = module.service.alerting_target
}
