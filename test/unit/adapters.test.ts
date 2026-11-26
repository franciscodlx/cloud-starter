import { describe, expect, it } from 'vitest';
import { OtelBusinessMetrics } from '../../src/infrastructure/observability/otel-business-metrics.js';
import { systemClock, uuidGenerator } from '../../src/infrastructure/system/system.js';

describe('adaptadores de infraestructura', () => {
  it('systemClock devuelve la hora actual', () => {
    const before = Date.now();
    expect(systemClock.now().getTime()).toBeGreaterThanOrEqual(before);
  });

  it('uuidGenerator genera UUID v4 únicos', () => {
    const a = uuidGenerator.next();
    expect(a).toMatch(/^[0-9a-f-]{36}$/);
    expect(uuidGenerator.next()).not.toBe(a);
  });

  it('OtelBusinessMetrics funciona sin SDK registrado (no-op)', () => {
    const metrics = new OtelBusinessMetrics();
    expect(() => {
      metrics.taskCreated();
      metrics.taskCompleted();
    }).not.toThrow();
  });
});
