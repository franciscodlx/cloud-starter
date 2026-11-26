import type { FastifyInstance } from 'fastify';

export type ReadinessCheck = () => Promise<boolean>;

/**
 * - /health/live  → el proceso responde (liveness). No consulta dependencias: si fallara por
 *   una BD caída, el orquestador reiniciaría contenedores sanos en bucle.
 * - /health/ready → puede recibir tráfico (readiness). Consulta dependencias y el estado de apagado.
 */
export function healthRoutes(
  app: FastifyInstance,
  deps: { checks: Record<string, ReadinessCheck>; isShuttingDown: () => boolean; version: string },
): void {
  app.get('/health/live', () => ({ status: 'ok', version: deps.version }));

  app.get('/health/ready', async (_request, reply) => {
    const entries = await Promise.all(
      Object.entries(deps.checks).map(
        async ([name, check]) => [name, await check().catch(() => false)] as const,
      ),
    );
    const checks = Object.fromEntries(entries);
    const ready = !deps.isShuttingDown() && entries.every(([, ok]) => ok);
    return reply.status(ready ? 200 : 503).send({ status: ready ? 'ok' : 'unavailable', checks });
  });
}
