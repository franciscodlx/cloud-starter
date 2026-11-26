# Runbook: servicio caído / hosts no saludables

1. `scripts/smoke-test.sh <url>` para confirmar desde fuera.
2. AWS: ECS → Service → Events (¿las tareas fallan al arrancar? ¿`CannotPullContainerError`?).
   Azure: Container App → Revisions → estado de la revisión y logs del sistema (`ContainerAppSystemLogs_CL`).
3. Arranque fallido por configuración → el log muestra `Configuración inválida: ...` (fail fast de zod).
4. Imagen no disponible → verifica el digest en ECR o ACR y el permiso AcrPull de la identidad.
5. Mitiga con [rollback.md](rollback.md).
