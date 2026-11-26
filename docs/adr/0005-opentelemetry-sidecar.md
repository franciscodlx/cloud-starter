# ADR-0005: OpenTelemetry con un collector sidecar por nube

- Estado: aceptado
- Fecha: 2026-11-26

## Decisión
La app solo conoce OTLP (`localhost:4318`). Un collector sidecar traduce al backend nativo: ADOT en AWS (X-Ray y CloudWatch EMF) y OTel Collector contrib con el exporter `azuremonitor` en Azure. Los logs salen por stdout en JSON con `trace_id`.

## Consecuencias
- (+) El mismo artefacto funciona en cualquier nube y en local; cambiar a Grafana Cloud, Datadog o Honeycomb es cuestión de configuración.
- (+) Si el sidecar falla, la app sigue sirviendo (`essential: false`).
- (−) El sidecar consume 64–256 MB por réplica.
