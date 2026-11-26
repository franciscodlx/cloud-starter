variable "region" {
  type    = string
  default = "us-east-1"
}

variable "repository" {
  description = "owner/repo de GitHub, para trazabilidad en tags."
  type        = string
}

variable "environment" {
  type = string
}

variable "image" {
  description = "Imagen por digest; la inyecta el pipeline (-var image=...)."
  type        = string
}

variable "sizing" {
  description = "Dimensionamiento del servicio por entorno."
  type = object({
    cpu               = number
    memory_gb         = number
    min_replicas      = number
    max_replicas      = number
    high_availability = bool
  })
}

variable "certificate_arn" {
  type    = string
  default = null
}

variable "alert_emails" {
  type    = list(string)
  default = []
}

variable "log_retention_days" {
  type    = number
  default = 30
}
