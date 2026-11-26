# CLAUDE.md — cloud-starter

Plantilla multi-nube (AWS + Azure): servicio Node/TS hexagonal, IaC OpenTofu, GitHub Actions, SonarQube, OpenTelemetry.
Documentación en español; identificadores de código en inglés.

## Comandos
- `pnpm verify`: formato, lint, typecheck y tests con cobertura (umbrales en `vitest.config.ts`).
- `make iac-check`: `tofu fmt`, contrato de módulos y validate de todas las raíces.
- `actionlint`: valida los workflows.
- `scripts/tofu.sh <aws|azure> <dev|prod> <plan|apply|output>`: opera los stacks.

## Reglas
- Respeta la regla de dependencias: `domain` ← `application` ← `infrastructure`/`interfaces`. ESLint la hace cumplir.
- Las dependencias concretas solo se instancian en `src/composition-root.ts`.
- El contrato de IaC vive en `infra/modules/contract.variables.tf`. Si lo cambias, cópialo a cada módulo `*-container-service` y ejecuta `scripts/check-iac-contract.sh`.
- Las imágenes se referencian siempre por digest; nunca uses tags mutables en la IaC.
- No añadas secretos de nube a GitHub: la autenticación es por OIDC (ver ADR-0004).
- TypeScript está fijado en 6.0.x porque typescript-eslint 8 no soporta 7.
- Cada decisión de arquitectura nueva lleva su ADR en `docs/adr/`.
