resource "azurerm_monitor_action_group" "this" {
  name                = "ag-${local.full_name}"
  resource_group_name = azurerm_resource_group.this.name
  short_name          = substr(replace(local.full_name, "-", ""), 0, 12)
  tags                = local.tags

  dynamic "email_receiver" {
    for_each = var.alert_emails
    content {
      name                    = "email-${email_receiver.key}"
      email_address           = email_receiver.value
      use_common_alert_schema = true
    }
  }
}

# Burn rate rápido del error budget sobre las requests que reporta OTel a Application Insights.
resource "azurerm_monitor_scheduled_query_rules_alert_v2" "error_budget_fast_burn" {
  name                 = "${local.full_name}-error-budget-fast-burn"
  description          = "Ratio de 5xx > 14.4x el error budget. Runbook: docs/runbooks/high-error-rate.md"
  resource_group_name  = azurerm_resource_group.this.name
  location             = azurerm_resource_group.this.location
  scopes               = [azurerm_application_insights.this.id]
  severity             = 1
  evaluation_frequency = "PT5M"
  window_duration      = "PT1H"
  tags                 = local.tags

  criteria {
    query                   = <<-KQL
      requests
      | summarize total = count(), errors = countif(toint(resultCode) >= 500)
      | extend error_ratio = iif(total == 0, 0.0, todouble(errors) / total)
    KQL
    time_aggregation_method = "Maximum"
    metric_measure_column   = "error_ratio"
    operator                = "GreaterThan"
    threshold               = 14.4 * local.error_budget

    failing_periods {
      minimum_failing_periods_to_trigger_alert = 1
      number_of_evaluation_periods             = 1
    }
  }

  action {
    action_groups = [azurerm_monitor_action_group.this.id]
  }
}

resource "azurerm_monitor_scheduled_query_rules_alert_v2" "latency_p95" {
  name                 = "${local.full_name}-latency-p95"
  description          = "p95 > ${var.slo_latency_p95_ms} ms. Runbook: docs/runbooks/high-latency.md"
  resource_group_name  = azurerm_resource_group.this.name
  location             = azurerm_resource_group.this.location
  scopes               = [azurerm_application_insights.this.id]
  severity             = 2
  evaluation_frequency = "PT5M"
  window_duration      = "PT15M"
  tags                 = local.tags

  criteria {
    query                   = "requests | summarize p95 = percentile(duration, 95)"
    time_aggregation_method = "Maximum"
    metric_measure_column   = "p95"
    operator                = "GreaterThan"
    threshold               = var.slo_latency_p95_ms

    failing_periods {
      minimum_failing_periods_to_trigger_alert = 2
      number_of_evaluation_periods             = 3
    }
  }

  action {
    action_groups = [azurerm_monitor_action_group.this.id]
  }
}
