environment = "dev"
sizing = {
  cpu               = 0.25
  memory_gb         = 0.5
  min_replicas      = 0 # scale-to-zero en dev
  max_replicas      = 2
  high_availability = false
}
log_retention_days = 30
