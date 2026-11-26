# Arquitectura

## 1. Aplicación: arquitectura hexagonal (puertos y adaptadores)

```mermaid
flowchart LR
  subgraph interfaces["interfaces/ (adaptadores de entrada)"]
    HTTP[HTTP · Fastify<br/>routes, validación zod,<br/>Problem Details]
  end
  subgraph application["application/ (casos de uso)"]
    UC[CreateTask · GetTask<br/>ListTasks · CompleteTask]
    P[[Puertos: Clock, IdGenerator,<br/>BusinessMetrics]]
  end
  subgraph domain["domain/ (núcleo)"]
    E[Task + invariantes]
    R[[Puerto: TaskRepository]]
    DE[DomainError]
  end
  subgraph infrastructure["infrastructure/ (adaptadores de salida)"]
    MEM[InMemoryTaskRepository]
    OTEL[OtelBusinessMetrics]
    SYS[systemClock · uuid]
    CFG[config zod · logger pino · telemetry OTel]
  end
  HTTP --> UC --> E
  UC --> R
  UC --> P
  MEM -. implementa .-> R
  OTEL -. implementa .-> P
  SYS -. implementa .-> P
```

**Regla de dependencias**: las flechas apuntan siempre hacia el dominio. `domain/` no importa nada externo;
`application/` solo importa `domain/`. Lo hace cumplir ESLint (`no-restricted-imports` en `eslint.config.js`),
así que una violación rompe el CI.

**Composition root** (`src/composition-root.ts`): único lugar donde se instancian implementaciones concretas
(DI manual, sin contenedor mágico). Los tests inyectan fakes (`test/support/fakes.ts`).

### Para añadir persistencia real
1. Crea `src/infrastructure/persistence/dynamo-task-repository.ts` (o Cosmos/Postgres) que implemente `TaskRepository`.
2. Ejecuta los tests del contrato del repositorio contra él.
3. Cámbialo en el composition root, según `CLOUD_PROVIDER`. Dominio y casos de uso no se tocan.

### Decisiones transversales
| Aspecto | Implementación |
|---|---|
| Configuración | 12-factor, validada con zod al arrancar (fail fast) |
| Errores | `DomainError` → RFC 9457 Problem Details; los 5xx nunca exponen detalles |
| Salud | `/health/live` (proceso) vs `/health/ready` (dependencias + apagado) |
| Apagado ordenado | SIGTERM → readiness 503 → drenaje de 5 s → `close()` → exit 0 |
| Seguridad HTTP | HSTS, CSP, nosniff, frame-deny, no-store; límite de body de 64 KB |
| Trazabilidad | `x-request-id` propagado; `trace_id` en cada log |

## 2. Infraestructura: contrato común, implementación por nube

```mermaid
flowchart TB
  C[[contract.variables.tf<br/>name · environment · image@digest · cpu · memory_gb<br/>min/max_replicas · high_availability · SLOs · alert_emails]]
  C --> AWSM[aws-container-service]
  C --> AZM[azure-container-service]
  subgraph AWS
    AWSM --> VPC[VPC multi-AZ<br/>subredes privadas + NAT + flow logs]
    AWSM --> ALB[ALB TLS 1.3]
    AWSM --> ECS[ECS Fargate<br/>app + sidecar ADOT]
    AWSM --> CW[CloudWatch alarms<br/>burn rate · p95 · unhealthy → SNS]
    ECS --> XR[X-Ray + CloudWatch EMF]
  end
  subgraph Azure
    AZM --> VNET[VNet + subred delegada]
    AZM --> CAE[Container Apps Env<br/>zone redundant en prod]
    AZM --> CA[Container App<br/>app + sidecar OTel Collector]
    AZM --> AM[Scheduled query alerts<br/>burn rate · p95 → Action Group]
    CA --> AI[Application Insights<br/>+ Log Analytics]
  end
```

Los módulos tienen **la misma interfaz** (variables y outputs obligatorios). `scripts/check-iac-contract.sh`
lo verifica en CI. Añadir GCP (Cloud Run) = nuevo módulo `gcp-container-service` + stack + matriz en CD.

| Capa | AWS | Azure |
|---|---|---|
| Cómputo | ECS Fargate (Spot en dev) | Container Apps (scale-to-zero en dev) |
| Entrada | ALB + ACM | Ingress administrado (TLS automático) |
| Red | VPC, subredes privadas, NAT | VNet, subred delegada |
| Registry | ECR (inmutable, scan on push) | ACR (sin admin user) |
| Identidad app | IAM task role | User-assigned managed identity |
| Telemetría | ADOT → X-Ray / CloudWatch | OTel Collector → Application Insights |
| Logs | CloudWatch Logs | Log Analytics |
| Alertas | CloudWatch → SNS | Azure Monitor → Action Group |
| Estado IaC | S3 + lockfile nativo | Blob Storage + lease, auth Entra ID |
| CI/CD auth | OIDC → IAM roles | OIDC → federated managed identities |

## 3. Entrega continua

```mermaid
flowchart LR
  PR[Pull Request] --> G{Quality gates}
  G -->|app · sonar · seguridad · iac · contenedor · commitlint · plan| M[merge a main]
  M --> B[build una vez<br/>SBOM · provenance · cosign]
  B --> D1[dev AWS] & D2[dev Azure]
  M --> RP[Release Please PR] --> T[tag vX.Y.Z]
  T --> B2[mismo pipeline] --> A{aprobación<br/>Environment prod}
  A --> P1[prod AWS] --> P2[prod Azure]
```

## 4. Observabilidad

- **Señales**: trazas + métricas por OTLP (OpenTelemetry, vendor-neutral) y logs JSON a stdout con `trace_id`.
- **RED** por ruta (rate, errors, duration) gracias a la instrumentación automática HTTP/Fastify, más
  métricas de negocio (`tasks.created`, `tasks.completed`) a través del puerto `BusinessMetrics`.
- **SLOs como código**: `observability/slo/slo.yaml` (OpenSLO) → alertas multi-ventana por burn rate
  en Prometheus (local), CloudWatch (AWS) y Azure Monitor (Azure), cada una con su runbook.
- **Local**: `make up` → Grafana en http://localhost:3000 con el dashboard ya provisionado.
