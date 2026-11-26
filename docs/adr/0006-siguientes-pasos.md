# ADR-0006: Fuera del alcance inicial (backlog priorizado)

- Estado: aceptado
- Fecha: 2026-11-26

1. **WAF** (AWS WAF en el ALB y Azure Front Door con WAF): obligatorio antes de exponer datos reales.
2. **Persistencia real** (DynamoDB o Cosmos DB, o Postgres administrado) con migraciones y tests de contrato del repositorio.
3. **Gestión de secretos** de la app (Secrets Manager o Key Vault referenciados desde la task definition o los secrets de Container Apps).
4. **Despliegue canario** (CodeDeploy blue/green en ECS y traffic splitting entre revisiones en Container Apps).
5. **Dominio propio** (Route 53 o Azure DNS y certificados).
6. **Tests de carga** (k6) como gate antes de promover a prod.
7. **Políticas de costes**: budgets y alertas de anomalías por cuenta y suscripción.
