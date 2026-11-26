variable "subscription_id" {
  type = string
}

variable "location" {
  type    = string
  default = "mexicocentral"
}

variable "repository" {
  description = "owner/repo de GitHub, para trazabilidad en tags."
  type        = string
}

variable "environment" {
  type = string
}

variable "image" {
  description = "Imagen por digest en el ACR; la inyecta el pipeline (-var image=...)."
  type        = string
}

variable "acr_id" {
  type = string
}

variable "acr_login_server" {
  type = string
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

variable "alert_emails" {
  type    = list(string)
  default = []
}

variable "log_retention_days" {
  type    = number
  default = 30
}
