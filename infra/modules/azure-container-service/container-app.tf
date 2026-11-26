resource "azurerm_container_app_environment" "this" {
  name                           = "cae-${local.full_name}"
  location                       = azurerm_resource_group.this.location
  resource_group_name            = azurerm_resource_group.this.name
  log_analytics_workspace_id     = azurerm_log_analytics_workspace.this.id
  infrastructure_subnet_id       = azurerm_subnet.apps.id
  zone_redundancy_enabled        = var.high_availability
  internal_load_balancer_enabled = false
  tags                           = local.tags

  workload_profile {
    name                  = "Consumption"
    workload_profile_type = "Consumption"
  }
}

# Identidad administrada: la app se autentica contra ACR (y otros servicios) sin credenciales.
resource "azurerm_user_assigned_identity" "app" {
  name                = "id-${local.full_name}"
  location            = azurerm_resource_group.this.location
  resource_group_name = azurerm_resource_group.this.name
  tags                = local.tags
}

resource "azurerm_role_assignment" "acr_pull" {
  scope                = var.acr_id
  role_definition_name = "AcrPull"
  principal_id         = azurerm_user_assigned_identity.app.principal_id
}

locals {
  # Config del collector inyectada por variable de entorno (confmap provider `env:`), sin volúmenes.
  otel_collector_config = yamlencode({
    receivers = { otlp = { protocols = { http = { endpoint = "localhost:4318" } } } }
    processors = {
      memory_limiter = { check_interval = "1s", limit_percentage = 80, spike_limit_percentage = 20 }
      batch          = {}
    }
    exporters = { azuremonitor = { connection_string = "$${env:APPLICATIONINSIGHTS_CONNECTION_STRING}" } }
    service = {
      pipelines = {
        traces  = { receivers = ["otlp"], processors = ["memory_limiter", "batch"], exporters = ["azuremonitor"] }
        metrics = { receivers = ["otlp"], processors = ["memory_limiter", "batch"], exporters = ["azuremonitor"] }
      }
    }
  })

  app_env = merge(var.app_environment, {
    NODE_ENV                    = "production"
    PORT                        = tostring(var.container_port)
    DEPLOY_ENV                  = var.environment
    CLOUD_PROVIDER              = "azure"
    OTEL_SERVICE_NAME           = var.name
    OTEL_RESOURCE_ATTRIBUTES    = "deployment.environment.name=${var.environment},cloud.provider=azure"
    OTEL_EXPORTER_OTLP_ENDPOINT = "http://localhost:4318"
    OTEL_EXPORTER_OTLP_PROTOCOL = "http/protobuf"
    OTEL_TRACES_EXPORTER        = "otlp"
    OTEL_METRICS_EXPORTER       = "otlp"
    OTEL_LOGS_EXPORTER          = "none" # logs vía stdout → Log Analytics (con trace_id)
  })
}

resource "azurerm_container_app" "this" {
  name                         = "ca-${local.full_name}"
  resource_group_name          = azurerm_resource_group.this.name
  container_app_environment_id = azurerm_container_app_environment.this.id
  revision_mode                = "Single"
  workload_profile_name        = "Consumption"
  tags                         = local.tags

  identity {
    type         = "UserAssigned"
    identity_ids = [azurerm_user_assigned_identity.app.id]
  }

  registry {
    server   = var.acr_login_server
    identity = azurerm_user_assigned_identity.app.id
  }

  secret {
    name  = "appinsights-connection-string"
    value = azurerm_application_insights.this.connection_string
  }

  ingress {
    external_enabled           = true
    target_port                = var.container_port
    transport                  = "http"
    allow_insecure_connections = false

    traffic_weight {
      latest_revision = true
      percentage      = 100
    }
  }

  template {
    min_replicas                     = var.min_replicas
    max_replicas                     = var.max_replicas
    termination_grace_period_seconds = 20

    http_scale_rule {
      name                = "http-concurrency"
      concurrent_requests = "50"
    }

    container {
      name   = "app"
      image  = var.image
      cpu    = var.cpu
      memory = "${var.memory_gb}Gi"

      dynamic "env" {
        for_each = local.app_env
        content {
          name  = env.key
          value = env.value
        }
      }

      liveness_probe {
        transport        = "HTTP"
        port             = var.container_port
        path             = var.liveness_path
        initial_delay    = 5
        interval_seconds = 10
      }

      readiness_probe {
        transport        = "HTTP"
        port             = var.container_port
        path             = var.health_check_path
        interval_seconds = 5
      }

      startup_probe {
        transport        = "HTTP"
        port             = var.container_port
        path             = var.liveness_path
        interval_seconds = 2
      }
    }

    container {
      name   = "otel-collector"
      image  = var.otel_collector_image
      cpu    = 0.25
      memory = "0.5Gi"
      args   = ["--config=env:OTELCOL_CONFIG"]

      env {
        name  = "OTELCOL_CONFIG"
        value = local.otel_collector_config
      }

      env {
        name        = "APPLICATIONINSIGHTS_CONNECTION_STRING"
        secret_name = "appinsights-connection-string"
      }
    }
  }

  depends_on = [azurerm_role_assignment.acr_pull]
}
