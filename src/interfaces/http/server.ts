import { randomUUID } from 'node:crypto';
import Fastify, { type FastifyBaseLogger, type FastifyInstance } from 'fastify';
import { errorHandler } from './error-handler.js';
import { healthRoutes, type ReadinessCheck } from './routes/health.js';
import { taskRoutes, type TaskUseCases } from './routes/tasks.js';

export interface HttpServerDeps {
  logger: FastifyBaseLogger;
  useCases: TaskUseCases;
  readiness: Record<string, ReadinessCheck>;
  isShuttingDown: () => boolean;
  version: string;
}

const SECURITY_HEADERS = {
  'x-content-type-options': 'nosniff',
  'x-frame-options': 'DENY',
  'referrer-policy': 'no-referrer',
  'strict-transport-security': 'max-age=63072000; includeSubDomains',
  'content-security-policy': "default-src 'none'; frame-ancestors 'none'",
  'cache-control': 'no-store',
} as const;

export function buildHttpServer(deps: HttpServerDeps): FastifyInstance {
  const app = Fastify({
    loggerInstance: deps.logger,
    bodyLimit: 64 * 1024,
    // Propaga el request-id del balanceador (ALB / Front Door) o genera uno.
    requestIdHeader: 'x-request-id',
    genReqId: () => randomUUID(),
    trustProxy: true,
  });

  app.addHook('onSend', async (request, reply) => {
    reply.headers({ ...SECURITY_HEADERS, 'x-request-id': request.id });
  });

  app.setErrorHandler(errorHandler);
  app.setNotFoundHandler((request, reply) =>
    reply
      .status(404)
      .type('application/problem+json')
      .send({
        type: 'https://errors.cloud-starter.dev/not_found',
        title: 'NOT_FOUND',
        status: 404,
        detail: `Ruta ${request.method} ${request.url} no existe`,
        instance: request.url,
        code: 'NOT_FOUND',
        requestId: request.id,
      }),
  );

  healthRoutes(app, { checks: deps.readiness, isShuttingDown: deps.isShuttingDown, version: deps.version });
  taskRoutes(app, deps.useCases);
  return app;
}
