# Variables exclusivas de AWS (fuera del contrato común).

variable "vpc_cidr" {
  description = "CIDR de la VPC dedicada al servicio."
  type        = string
  default     = "10.40.0.0/16"
}

variable "certificate_arn" {
  description = "ARN de ACM para HTTPS en el ALB. null = solo HTTP (válido únicamente en dev)."
  type        = string
  default     = null
}

variable "adot_image" {
  description = "Imagen del AWS Distro for OpenTelemetry Collector (sidecar)."
  type        = string
  default     = "public.ecr.aws/aws-observability/aws-otel-collector:v0.43.3"
}

variable "alb_access_logs_bucket" {
  description = "Bucket S3 para access logs del ALB. null = deshabilitado."
  type        = string
  default     = null
}
