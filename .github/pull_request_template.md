## Qué cambia y por qué

## Tipo
- [ ] feat  - [ ] fix  - [ ] refactor  - [ ] infra  - [ ] docs  - [ ] chore

## Checklist
- [ ] Tests nuevos/actualizados (la cobertura no baja)
- [ ] Sin secretos ni configuración sensible en el diff
- [ ] Si toca `infra/`: revisé el `plan` de AWS y Azure en los checks del PR
- [ ] Si cambia el contrato de IaC: actualicé ambos módulos y `infra/modules/contract.variables.tf`
- [ ] Si es una decisión de arquitectura: añadí un ADR en `docs/adr/`
- [ ] Observabilidad: logs/métricas/trazas para el nuevo comportamiento
