/**
 * Bootstrap de OpenTelemetry. Se carga ANTES que la app con `node --import` para que la
 * auto-instrumentación (http, fastify, pino…) pueda parchear los módulos.
 *
 * Toda la configuración es estándar vía variables OTEL_* (endpoint, protocolo, exporters,
 * muestreo), así el mismo artefacto exporta a un collector local, a ADOT en AWS o a
 * Azure Monitor sin recompilar.
 */
import { register } from 'node:module';
import { getNodeAutoInstrumentations } from '@opentelemetry/auto-instrumentations-node';
import { NodeSDK } from '@opentelemetry/sdk-node';

// Soporte ESM: registra el hook de import-in-the-middle. OTel aún no publica un hook
// compatible con `module.registerHooks()`; migrar cuando esté disponible.
// eslint-disable-next-line @typescript-eslint/no-deprecated
register('@opentelemetry/instrumentation/hook.mjs', import.meta.url);

if (process.env.OTEL_SDK_DISABLED !== 'true') {
  const sdk = new NodeSDK({
    instrumentations: [
      getNodeAutoInstrumentations({
        // Ruido sin valor diagnóstico.
        '@opentelemetry/instrumentation-fs': { enabled: false },
        '@opentelemetry/instrumentation-dns': { enabled: false },
        '@opentelemetry/instrumentation-net': { enabled: false },
        '@opentelemetry/instrumentation-http': {
          ignoreIncomingRequestHook: (req) => req.url?.startsWith('/health') ?? false,
        },
      }),
    ],
  });
  sdk.start();

  const shutdown = (): void => {
    sdk.shutdown().catch(() => undefined);
  };
  process.once('SIGTERM', shutdown);
  process.once('SIGINT', shutdown);
}
