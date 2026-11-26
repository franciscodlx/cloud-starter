# Política de seguridad

## Reportar una vulnerabilidad
No abras un issue público. Usa **GitHub → Security → Report a vulnerability** (private advisory).
Respuesta inicial en 72 h hábiles.

## Controles incluidos en el starter

| Capa | Control |
|---|---|
| Código | ESLint strict, CodeQL (`security-extended`), SonarQube Quality Gate |
| Secretos | Gitleaks en pre-commit y CI; `.env*` ignorados; redacción de campos sensibles en logs |
| Dependencias | `pnpm audit`, Trivy fs, Renovate con alertas de vulnerabilidad inmediatas |
| Contenedor | Distroless, usuario no root, FS de solo lectura, `cap_drop ALL`, Trivy image, hadolint |
| Supply chain | SBOM (SPDX), provenance SLSA, firma keyless con cosign, verificación de firma antes de desplegar, despliegue por digest |
| Identidad CI/CD | OIDC federado (sin claves de larga duración); rol de *plan* solo lectura; rol de *deploy* limitado a GitHub Environments |
| IaC | Checkov + tflint; estado cifrado, versionado, sin acceso público ni claves compartidas |
| Runtime | Tareas en subredes privadas; SG solo desde el ALB; TLS 1.2+/1.3; cabeceras de seguridad HTTP; errores 5xx sin detalles internos |

Excepciones de Checkov documentadas con justificación en `infra/.checkov.yaml`.
