import { pino, type Logger } from 'pino';
import type { Config } from '../config/config.js';

/**
 * Logs JSON estructurados a stdout (12-factor). La instrumentación de OTel para pino
 * inyecta trace_id/span_id, lo que permite correlacionar logs ↔ trazas en CloudWatch,
 * Azure Monitor o Grafana.
 */
export function createLogger(config: Pick<Config, 'logLevel' | 'service' | 'env'>): Logger {
  return pino({
    level: config.logLevel,
    base: {
      service: config.service.name,
      version: config.service.version,
      env: config.service.deployEnv,
      cloud: config.service.cloud,
    },
    timestamp: pino.stdTimeFunctions.isoTime,
    formatters: { level: (label) => ({ level: label }) },
    redact: {
      paths: ['req.headers.authorization', 'req.headers.cookie', '*.password', '*.token', '*.secret'],
      censor: '[REDACTED]',
    },
    ...(config.env === 'development' ? { transport: { target: 'pino-pretty' } } : {}),
  });
}
