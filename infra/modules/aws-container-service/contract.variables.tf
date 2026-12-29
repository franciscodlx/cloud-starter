# ─────────────────────────────────────────────────────────────────────────────
# CONTRATO COMÚN de los módulos *-container-service (el "puerto" de la IaC).
# Este archivo es la fuente de verdad: se copia como `contract.variables.tf` en cada
# módulo de nube y `scripts/check-iac-contract.sh` falla en CI si divergen.
# Variables exclusivas de una nube van en `provider.variables.tf` de ese módulo.
# ─────────────────────────────────────────────────────────────────────────────

variable "name" {
  description = "Nombre lógico del servicio (minúsculas, guiones)."
  type        = string
  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{2,20}$", var.name))
    error_message = "name: 3-21 caracteres, minúsculas, dígitos y guiones, empezando por letra."
  }
}

variable "environment" {
  description = "Entorno de despliegue."
  type        = string
  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "environment debe ser dev, staging o prod."
  }
}

variable "image" {
  description = "Referencia inmutable de la imagen (registry/repo@sha256:...). Nunca un tag mutable."
  type        = string
  validation {
    condition     = can(regex("@sha256:[a-f0-9]{64}$", var.image))
    error_message = "image debe fijarse por digest (@sha256:...) para despliegues reproducibles."
  }
}

variable "container_port" {
  description = "Puerto HTTP que expone el contenedor."
  type        = number
  default     = 8080
}

variable "cpu" {
  description = "vCPU por réplica (0.25, 0.5, 1, 2)."
  type        = number
  default     = 0.5
  validation {
    condition     = contains([0.25, 0.5, 1, 2], var.cpu)
    error_message = "cpu debe ser 0.25, 0.5, 1 o 2 (combinaciones válidas en Fargate y Container Apps)."
  }
}

variable "memory_gb" {
  description = "Memoria por réplica en GB. Debe ser 2x cpu (regla común a Fargate y Container Apps consumo)."
  type        = number
  default     = 1
}

variable "min_replicas" {
  description = "Réplicas mínimas."
  type        = number
  default     = 1
}

variable "max_replicas" {
  description = "Réplicas máximas para autoescalado."
  type        = number
  default     = 3
  validation {
    condition     = var.max_replicas >= 1 && var.max_replicas <= 30
    error_message = "max_replicas debe estar entre 1 y 30."
  }
}

variable "high_availability" {
  description = "Despliegue multi-AZ/zona y redundancia de red. true en prod."
  type        = bool
  default     = false
}

variable "health_check_path" {
  description = "Ruta de readiness."
  type        = string
  default     = "/health/ready"
}

# Parte del contrato aunque una nube no la use (el ALB de AWS solo sondea readiness).
# tflint-ignore: terraform_unused_declarations
variable "liveness_path" {
  description = "Ruta de liveness."
  type        = string
  default     = "/health/live"
}

variable "app_environment" {
  description = "Variables de entorno NO sensibles para la app. Los secretos se referencian desde el gestor de secretos de cada nube."
  type        = map(string)
  default     = {}
}

variable "log_retention_days" {
  description = "Retención de logs."
  type        = number
  default     = 30
}

variable "alert_emails" {
  description = "Destinatarios de alertas operativas (SLO)."
  type        = list(string)
  default     = []
}

variable "slo_availability_target" {
  description = "Objetivo de disponibilidad (fracción). Ver observability/slo/slo.yaml."
  type        = number
  default     = 0.999
}

variable "slo_latency_p95_ms" {
  description = "Umbral de latencia p95 en milisegundos."
  type        = number
  default     = 300
}

variable "tags" {
  description = "Etiquetas adicionales (cost center, owner...)."
  type        = map(string)
  default     = {}
}
