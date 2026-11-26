# Variables exclusivas de Azure (fuera del contrato común).

variable "location" {
  description = "Región de Azure."
  type        = string
  default     = "mexicocentral"
}

variable "acr_id" {
  description = "ID del Azure Container Registry (creado en bootstrap) para conceder AcrPull."
  type        = string
}

variable "acr_login_server" {
  description = "Login server del ACR (p.ej. cloudstarter.azurecr.io)."
  type        = string
}

variable "vnet_cidr" {
  description = "Espacio de direcciones de la VNet del entorno de Container Apps."
  type        = string
  default     = "10.50.0.0/16"
}

variable "otel_collector_image" {
  description = "Imagen del OpenTelemetry Collector contrib (sidecar con exporter azuremonitor)."
  type        = string
  default     = "otel/opentelemetry-collector-contrib:0.115.1"
}
