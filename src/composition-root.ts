import type { FastifyInstance } from 'fastify';
import type { Logger } from 'pino';
import type { BusinessMetrics, Clock, IdGenerator } from './application/ports.js';
import { CompleteTask, CreateTask, GetTask, ListTasks } from './application/task/index.js';
import type { Config } from './infrastructure/config/config.js';
import { OtelBusinessMetrics } from './infrastructure/observability/otel-business-metrics.js';
import { InMemoryTaskRepository } from './infrastructure/persistence/in-memory-task-repository.js';
import { systemClock, uuidGenerator } from './infrastructure/system/system.js';
import { buildHttpServer } from './interfaces/http/server.js';

export interface AppOverrides {
  clock?: Clock;
  ids?: IdGenerator;
  metrics?: BusinessMetrics;
}

export interface App {
  http: FastifyInstance;
  markShuttingDown(): void;
}

/** Composition root: único lugar donde se conocen las implementaciones concretas (DI manual). */
export function createApp(config: Config, logger: Logger, overrides: AppOverrides = {}): App {
  const repository = new InMemoryTaskRepository();
  const clock = overrides.clock ?? systemClock;
  const ids = overrides.ids ?? uuidGenerator;
  const metrics = overrides.metrics ?? new OtelBusinessMetrics();
  let shuttingDown = false;

  const http = buildHttpServer({
    logger,
    version: config.service.version,
    isShuttingDown: () => shuttingDown,
    readiness: { repository: () => repository.ping() },
    useCases: {
      createTask: new CreateTask({ repository, clock, ids, metrics }),
      getTask: new GetTask(repository),
      listTasks: new ListTasks(repository),
      completeTask: new CompleteTask({ repository, clock, metrics }),
    },
  });

  return {
    http,
    markShuttingDown: () => {
      shuttingDown = true;
    },
  };
}
