output "service_url" {
  description = "URL pública del servicio."
  value       = "${local.https_enabled ? "https" : "http"}://${aws_lb.this.dns_name}"
}

output "log_query_hint" {
  description = "Dónde consultar logs."
  value       = "CloudWatch Logs Insights → log group ${aws_cloudwatch_log_group.app.name} (filtra por trace_id para correlacionar con X-Ray)"
}

output "alerting_target" {
  description = "SNS topic de alertas."
  value       = aws_sns_topic.alerts.arn
}

output "cluster_name" {
  value = aws_ecs_cluster.this.name
}

output "service_name" {
  value = aws_ecs_service.app.name
}
