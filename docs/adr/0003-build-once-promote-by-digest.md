# ADR-0003: Construir una vez y promover por digest

- Estado: aceptado
- Fecha: 2026-11-26

## Decisión
La imagen se construye una sola vez por commit, se publica en GHCR, se firma con cosign (keyless) y lleva SBOM y provenance. Cada despliegue verifica la firma, copia el **mismo digest** al registry nativo (ECR o ACR) con `crane` y la IaC solo acepta referencias `@sha256:` (lo valida la variable `image`).

## Consecuencias
- (+) Lo que se probó en dev es bit a bit lo que llega a prod.
- (+) Cada imagen tiene una cadena de custodia verificable (SLSA).
- (−) La imagen queda almacenada en tres registries; los costes se contienen con políticas de ciclo de vida.
