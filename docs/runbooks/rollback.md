# Runbook: rollback

**Automático**
- AWS: el *deployment circuit breaker* revierte solo si las tareas nuevas no quedan sanas.
- Azure: con `revision_mode = Single`, una revisión que no pasa readiness no recibe tráfico.

**Manual (preferido): redesplegar el digest anterior conocido**
1. Actions → `cd` → último run verde del entorno → copia el `image` (`...@sha256:...`).
2. Re-ejecuta ese run (*Re-run all jobs*); despliega exactamente ese digest.

**Emergencia (sin pipeline)**
- AWS: `aws ecs update-service --cluster <c> --service <s> --task-definition <family>:<revisión-anterior>`
- Azure: `az containerapp revision activate` sobre la revisión anterior y mueve el tráfico.
- Después, reconcilia el estado re-ejecutando el pipeline; si no, el siguiente `apply` revertirá el cambio manual.
