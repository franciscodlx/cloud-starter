variable "region" {
  description = "Región de AWS."
  type        = string
  default     = "us-east-1"
}

variable "repository" {
  description = "owner/repo de GitHub, para trazabilidad en tags."
  type        = string
}

variable "environment" {
  description = "Entorno a desplegar (dev | prod)."
  type        = string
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
  description = "ARN del certificado ACM para HTTPS (null = solo HTTP)."
  type        = string
  default     = null
}

variable "alert_emails" {
  description = "Correos que reciben las alertas."
  type        = list(string)
  default     = []
}

variable "log_retention_days" {
  description = "Días de retención de logs."
  type        = number
  default     = 30
}
