# Cloud Starter · multi-nube (AWS + Azure)

Plantilla lista para producción: **servicio con arquitectura hexagonal + IaC + CI/CD + quality gates + observabilidad**.
Clónala, cambia el dominio de ejemplo (`tasks`) por el tuyo y tendrás desde el día uno el mismo pipeline desplegando a AWS y Azure.

| Pilar | Qué incluye |
|---|---|
| **App** | Node 22 + TypeScript strict, Fastify, hexagonal (dominio puro, casos de uso, puertos/adaptadores), config validada con zod, Problem Details, health live/ready, graceful shutdown |
| **IaC** | OpenTofu · contrato común de módulo · AWS ECS Fargate + ALB + VPC · Azure Container Apps + VNet · bootstrap con estado remoto, registry y OIDC |
| **CI/CD** | GitHub Actions · build once, promote by digest · SBOM + SLSA provenance + cosign · dev automático, prod por tag con aprobación · Release Please |
| **Quality gates** | Prettier · ESLint strict (+ regla de dependencias) · tsc · Vitest con cobertura ≥ 85 % · **SonarQube Quality Gate** · CodeQL · Gitleaks · Trivy (fs + imagen) · pnpm audit · hadolint · tofu validate · tflint · Checkov · contrato IaC · commitlint |
| **Observabilidad** | OpenTelemetry (trazas + métricas OTLP), logs JSON con `trace_id`, sidecar ADOT/OTel Collector, SLOs como código (OpenSLO), alertas por burn rate, dashboard Grafana, runbooks |

## Inicio rápido (local)

```bash
make install        # dependencias + git hooks (lefthook)
make verify         # los mismos gates de app que el CI
make up             # app + Grafana/Prometheus/Tempo/Loki → http://localhost:3000
curl -XPOST localhost:8080/v1/tasks -H 'content-type: application/json' -d '{"title":"hola"}'
```

API: `POST /v1/tasks` · `GET /v1/tasks?limit&offset` · `GET /v1/tasks/:id` · `POST /v1/tasks/:id/complete` · `GET /health/live` · `GET /health/ready`

## Estructura

```
src/
  domain/            entidades, invariantes, puertos de repositorio (sin frameworks)
  application/       casos de uso + puertos técnicos (Clock, IdGenerator, BusinessMetrics)
  infrastructure/    adaptadores: persistencia, config, logger, OpenTelemetry
  interfaces/http/   Fastify: rutas, validación, errores, seguridad
  composition-root.ts · main.ts
test/                unit (dominio/casos de uso) + integration (HTTP)
infra/
  modules/           contract.variables.tf + aws-container-service + azure-container-service
  stacks/{aws,azure} raíz por nube; envs/<env>.tfvars y backend por entorno
  bootstrap/         estado remoto, registry y OIDC (una vez por cuenta/suscripción)
observability/       SLOs (OpenSLO), alertas Prometheus, dashboard Grafana
.github/             CI, CD, CodeQL, release, acción de login OIDC
docs/                arquitectura, ADRs, runbooks
scripts/             tofu.sh, smoke-test.sh, check-iac-contract.sh
```

## Puesta en marcha en la nube

### 1. Bootstrap (una vez, con credenciales de administrador)
```bash
# AWS
cd infra/bootstrap/aws
tofu init && tofu apply -var github_repository=<owner>/<repo>

# Azure
cd infra/bootstrap/azure
tofu init && tofu apply -var github_repository=<owner>/<repo> -var subscription_id=<SUB_ID>
```
> El estado del bootstrap queda local la primera vez. Después puedes migrarlo al backend que acaba de crear (`tofu init -migrate-state`).

### 2. Configurar GitHub
**Settings → Environments**: crea `dev` y `prod`. En `prod` añade *required reviewers* y limita los despliegues a los tags `v*`.

**Settings → Variables** (salidas del bootstrap):

| Variable | Origen |
|---|---|
| `AWS_REGION` | p. ej. `us-east-1` |
| `AWS_STATE_BUCKET` | `backend_bucket` |
| `AWS_ECR_REPOSITORY_URL` | `ecr_repository_url` |
| `AWS_PLAN_ROLE_ARN` / `AWS_DEPLOY_ROLE_ARN` | `github_plan_role_arn` / `github_deploy_role_arn` |
| `AZURE_TENANT_ID`, `AZURE_SUBSCRIPTION_ID`, `AZURE_PLAN_CLIENT_ID`, `AZURE_DEPLOY_CLIENT_ID`, `AZURE_ACR_LOGIN_SERVER`, `AZURE_ACR_ID` | `github_variables` |
| `AZURE_STATE_RESOURCE_GROUP` / `AZURE_STATE_STORAGE_ACCOUNT` | `backend_resource_group` / `backend_storage_account` |
| `SONAR_HOST_URL` | URL de tu SonarQube (o `https://sonarcloud.io`) |

**Secrets**: `SONAR_TOKEN` (obligatorio) y `RELEASE_TOKEN` (opcional, un PAT para que el tag de Release Please dispare `cd`).

**Branch protection en `main`**: exige los checks de `ci` y `codeql`, 1 aprobación de CODEOWNERS e historial lineal.

> Si una nube no está configurada (faltan sus variables), sus jobs de plan y deploy se omiten con un aviso. Puedes empezar solo con AWS o solo con Azure.

### 3. SonarQube
Crea el proyecto `cloud-starter` y define un Quality Gate (recomendado: *Sonar way*, con cobertura ≥ 85 % en código nuevo, 0 bugs, 0 vulnerabilidades y 0 hotspots sin revisar). El job `sonarqube` espera el resultado (`sonar.qualitygate.wait=true`) y bloquea el PR si no pasa.

### 4. Desplegar
- Merge a `main` → se despliega en **dev** en AWS y Azure.
- Merge del PR de Release Please → tag `vX.Y.Z` → **prod** (tras aprobación), una nube a la vez.

## Comandos

```bash
make help
make ci                         # gates de app + IaC + actionlint en local
make plan CLOUD=azure ENV=dev   # plan contra el backend real (requiere login)
make smoke URL=https://...
```

## Documentación
- [Arquitectura](docs/architecture.md)
- [ADRs](docs/adr/)
- [Runbooks](docs/runbooks/)
- [Seguridad](SECURITY.md)
- [Contribuir](CONTRIBUTING.md)
