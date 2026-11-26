# Runbook: latencia p95 alta

1. Revisa el panel *Duration p50/p95/p99* y compáralo con el tráfico: ¿subió el *rate*?
2. Satura CPU o memoria → ¿el autoescalado llegó a `max_replicas`? Súbelo en `envs/<env>.tfvars`.
3. Revisa *Event loop delay p99*: si pasa de 100 ms, hay trabajo síncrono bloqueante; busca spans largos sin I/O.
4. En las trazas lentas, identifica el span dominante (dependencia externa o lógica propia).
5. Si empezó tras un despliegue → [rollback.md](rollback.md).
