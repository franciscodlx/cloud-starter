# ADR-0002: OpenTofu con un contrato común por nube

- Estado: aceptado
- Fecha: 2026-11-26

## Contexto
Necesitamos IaC para AWS y Azure con un modelo operativo idéntico, sin caer en el mínimo común denominador ni en abstracciones que oculten cada nube.

## Decisión
- Usamos **OpenTofu** (licencia MPL, compatible con Terraform y con bloqueo de estado nativo en S3).
- Cada nube tiene un módulo **nativo** (`*-container-service`) que implementa un **contrato común** de variables y outputs. Lo específico de cada nube va en `provider.variables.tf`.
- Hay un stack raíz por nube y un `tfvars` por entorno (sin duplicar código entre entornos).
- Un bootstrap separado crea estado, registry e identidades OIDC.

## Alternativas descartadas
- **Pulumi o CDKTF multi-nube**: más potencia, pero más barrera de entrada y menos herramientas de escaneo.
- **Kubernetes en todas partes (EKS/AKS)**: es portable, pero su coste operativo es desproporcionado para un servicio stateless.
- **Terragrunt**: no es necesario mientras haya un solo servicio; se reevaluará si crece el número de stacks.

## Consecuencias
- (+) Cada nube usa sus servicios administrados idiomáticos (Fargate y Container Apps).
- (−) Dos implementaciones que mantener; el script de contrato evita que diverjan.
