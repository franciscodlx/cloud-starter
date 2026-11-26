import { setTimeout as sleep } from 'node:timers/promises';
import { createApp } from './composition-root.js';
import { loadConfig } from './infrastructure/config/config.js';
import { createLogger } from './infrastructure/observability/logger.js';

/** Tiempo para que el balanceador deje de enrutar tráfico tras marcar not-ready. */
const DRAIN_DELAY_MS = 5_000;

async function main(): Promise<void> {
  const config = loadConfig();
  const logger = createLogger(config);
  const app = createApp(config, logger);

  const shutdown = async (signal: string): Promise<void> => {
    logger.info({ signal }, 'shutdown requested');
    app.markShuttingDown();
    const force = setTimeout(() => {
      logger.error('shutdown timeout, forcing exit');
      process.exit(1);
    }, config.shutdownTimeoutMs);
    force.unref();
    if (config.env === 'production') await sleep(DRAIN_DELAY_MS);
    await app.http.close();
    logger.info('shutdown complete');
    process.exit(0);
  };

  process.once('SIGTERM', (s) => void shutdown(s));
  process.once('SIGINT', (s) => void shutdown(s));
  process.on('unhandledRejection', (reason) => {
    logger.fatal({ err: reason }, 'unhandled rejection');
    process.exit(1);
  });

  await app.http.listen({ host: config.host, port: config.port });
}

main().catch((error: unknown) => {
  process.stderr.write(`${error instanceof Error ? error.message : String(error)}\n`);
  process.exit(1);
});
