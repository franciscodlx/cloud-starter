module "service" {
  source = "../../modules/aws-container-service"

  name               = "cloud-starter"
  environment        = var.environment
  image              = var.image
  cpu                = var.sizing.cpu
  memory_gb          = var.sizing.memory_gb
  min_replicas       = var.sizing.min_replicas
  max_replicas       = var.sizing.max_replicas
  high_availability  = var.sizing.high_availability
  certificate_arn    = var.certificate_arn
  alert_emails       = var.alert_emails
  log_retention_days = var.log_retention_days

  app_environment = {
    LOG_LEVEL = var.environment == "prod" ? "info" : "debug"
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
