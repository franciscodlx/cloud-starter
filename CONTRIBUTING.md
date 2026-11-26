# Contribuir

## Flujo
1. Rama desde `main`: `feat/...`, `fix/...`, `infra/...`.
2. Commits **convencionales** (`feat:`, `fix:`, `refactor:`, `chore:`…) — los valida commitlint (hook + CI) y alimentan el versionado automático.
3. PR pequeño (< 400 líneas). Todos los checks deben estar verdes; al menos 1 aprobación de CODEOWNERS.
4. Squash merge. Release Please genera el changelog y el tag.

## Reglas de código
- **Arquitectura hexagonal** (ver `docs/architecture.md`). ESLint bloquea imports que violen la regla de dependencias.
- Dominio sin frameworks; casos de uso con dependencias inyectadas por constructor.
- Funciones cortas (complejidad ciclomática ≤ 10, ≤ 4 parámetros, ≤ 300 líneas por archivo).
- Nada de `any`, nada de `console.*` (usa el logger), nada de valores mágicos.
- Cada regla de negocio nueva → test unitario; cada endpoint nuevo → test de integración.
- Cobertura mínima: 85 % líneas / 80 % ramas (gate en vitest y SonarQube).

## IaC
- `tofu fmt` siempre. Variables con `description` y `validation` cuando aplique.
- Cambios al contrato común: edita `infra/modules/contract.variables.tf`, cópialo a cada módulo y ejecuta `scripts/check-iac-contract.sh`.
- Nunca recursos creados a mano en consola: si existe, está en código.

## Local
```bash
make install && make verify && make iac-check
```
