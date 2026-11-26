import { z } from 'zod';

/**
 * Configuración 12-factor: todo llega por variables de entorno y se valida al arrancar.
 * Si falta algo, el proceso falla rápido (fail fast) en lugar de comportarse de forma impredecible.
 */
const ConfigSchema = z.object({
  NODE_ENV: z.enum(['development', 'test', 'production']).default('production'),
  HOST: z.string().default('0.0.0.0'),
  PORT: z.coerce.number().int().min(1).max(65_535).default(8080),
  LOG_LEVEL: z.enum(['fatal', 'error', 'warn', 'info', 'debug', 'trace', 'silent']).default('info'),
  SERVICE_NAME: z.string().min(1).default('cloud-starter'),
  SERVICE_VERSION: z.string().min(1).default('0.0.0-dev'),
  DEPLOY_ENV: z.string().min(1).default('local'),
  CLOUD_PROVIDER: z.enum(['aws', 'azure', 'local']).default('local'),
  SHUTDOWN_TIMEOUT_MS: z.coerce.number().int().positive().default(10_000),
});

export type Config = Readonly<{
  env: z.infer<typeof ConfigSchema>['NODE_ENV'];
  host: string;
  port: number;
  logLevel: z.infer<typeof ConfigSchema>['LOG_LEVEL'];
  service: { name: string; version: string; deployEnv: string; cloud: string };
  shutdownTimeoutMs: number;
}>;

export class ConfigError extends Error {
  constructor(issues: string[]) {
    super(`Configuración inválida:\n- ${issues.join('\n- ')}`);
    this.name = 'ConfigError';
  }
}

export function loadConfig(source: NodeJS.ProcessEnv = process.env): Config {
  const parsed = ConfigSchema.safeParse(source);
  if (!parsed.success) {
    throw new ConfigError(parsed.error.issues.map((i) => `${i.path.join('.')}: ${i.message}`));
  }
  const e = parsed.data;
  return Object.freeze({
    env: e.NODE_ENV,
    host: e.HOST,
    port: e.PORT,
    logLevel: e.LOG_LEVEL,
    service: {
      name: e.SERVICE_NAME,
      version: e.SERVICE_VERSION,
      deployEnv: e.DEPLOY_ENV,
      cloud: e.CLOUD_PROVIDER,
    },
    shutdownTimeoutMs: e.SHUTDOWN_TIMEOUT_MS,
  });
}
