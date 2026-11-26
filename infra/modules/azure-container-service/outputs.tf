output "service_url" {
  description = "URL pública del servicio."
  value       = "https://${azurerm_container_app.this.ingress[0].fqdn}"
}

output "log_query_hint" {
  description = "Dónde consultar logs."
  value       = "Log Analytics ${azurerm_log_analytics_workspace.this.name} → ContainerAppConsoleLogs_CL (filtra por trace_id; trazas en Application Insights ${azurerm_application_insights.this.name})"
}

output "alerting_target" {
  description = "Action Group de alertas."
  value       = azurerm_monitor_action_group.this.id
}

output "resource_group_name" {
  value = azurerm_resource_group.this.name
}
