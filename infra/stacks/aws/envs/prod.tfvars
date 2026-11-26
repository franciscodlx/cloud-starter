environment = "prod"
sizing = {
  cpu               = 0.5
  memory_gb         = 1
  min_replicas      = 2
  max_replicas      = 10
  high_availability = true
}
log_retention_days = 90
# certificate_arn = "arn:aws:acm:us-east-1:<ACCOUNT_ID>:certificate/<ID>"   # obligatorio en prod
# alert_emails    = ["oncall@example.com"]
