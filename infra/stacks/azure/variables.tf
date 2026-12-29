variable "subscription_id" {
  description = "ID de la suscripción de Azure."
  type        = string
}

variable "location" {
  description = "Región de Azure."
  type        = string
  default     = "mexicocentral"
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
  description = "Imagen por digest en el ACR; la inyecta el pipeline (-var image=...)."
  type        = string
}

variable "acr_id" {
  description = "ID del Azure Container Registry."
  type        = string
}

variable "acr_login_server" {
  description = "Servidor de login del ACR."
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
