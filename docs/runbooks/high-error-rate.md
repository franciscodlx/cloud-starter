# Runbook: tasa de errores alta (burn rate del error budget)

**Alertas**: `ErrorBudgetFastBurn` / `*-error-budget-fast-burn` (page), `ErrorBudgetSlowBurn` (ticket)

1. **Confirmar el impacto**
   - AWS: CloudWatch → métrica `HTTPCode_Target_5XX_Count` del ALB.
   - Azure: Application Insights → Failures.
2. **¿Hubo un despliegue reciente?** Revisa la pestaña Actions → `cd`. Si coincide, haz **rollback** ([rollback.md](rollback.md)).
3. **Localizar la causa**
   - Logs con `level:"error"` y su `trace_id` → abre la traza en X-Ray o Application Insights.
     - AWS: `fields @timestamp, msg, err.message, trace_id | filter level = "error" | sort @timestamp desc`
     - Azure: `ContainerAppConsoleLogs_CL | where Log_s has '"level":"error"' | order by TimeGenerated desc`
4. **¿Es una dependencia?** Revisa `/health/ready` y los spans de las llamadas salientes.
5. **Mitigar**: rollback, escalar (`max_replicas`) o desactivar el feature.
6. **Postmortem** sin culpables en los 5 días hábiles siguientes si se consumió más del 20 % del budget mensual.
