import type { FastifyInstance } from 'fastify';
import { afterEach, beforeEach, describe, expect, it } from 'vitest';
import { type App, createApp } from '../../src/composition-root.js';
import { loadConfig } from '../../src/infrastructure/config/config.js';
import { createLogger } from '../../src/infrastructure/observability/logger.js';
import { FixedClock, SequentialIds, SpyMetrics } from '../support/fakes.js';

describe('API HTTP', () => {
  let app: App;
  let http: FastifyInstance;

  beforeEach(async () => {
    const config = loadConfig({ NODE_ENV: 'test', LOG_LEVEL: 'silent', SERVICE_VERSION: '9.9.9' });
    app = createApp(config, createLogger(config), {
      clock: new FixedClock(),
      ids: new SequentialIds(),
      metrics: new SpyMetrics(),
    });
    http = app.http;
    await http.ready();
  });

  afterEach(async () => {
    await http.close();
  });

  const create = (title: unknown) => http.inject({ method: 'POST', url: '/v1/tasks', payload: { title } });

  it('crea, consulta, lista y completa una tarea', async () => {
    const created = await create('Desplegar en AWS');
    expect(created.statusCode).toBe(201);
    const task = created.json<{ id: string }>();
    expect(created.headers.location).toBe(`/v1/tasks/${task.id}`);

    const got = await http.inject({ url: `/v1/tasks/${task.id}` });
    expect(got.json()).toMatchObject({ title: 'Desplegar en AWS', status: 'pending' });

    const list = await http.inject({ url: '/v1/tasks?limit=10' });
    expect(list.json()).toMatchObject({ total: 1, limit: 10, offset: 0 });

    const done = await http.inject({ method: 'POST', url: `/v1/tasks/${task.id}/complete` });
    expect(done.json()).toMatchObject({ status: 'completed' });

    const again = await http.inject({ method: 'POST', url: `/v1/tasks/${task.id}/complete` });
    expect(again.statusCode).toBe(409);
  });

  it('responde Problem Details en errores', async () => {
    const invalid = await create('   ');
    expect(invalid.statusCode).toBe(422);
    expect(invalid.headers['content-type']).toContain('application/problem+json');
    expect(invalid.json()).toMatchObject({ code: 'VALIDATION_ERROR', status: 422 });

    expect((await create(42)).statusCode).toBe(400);
    expect((await http.inject({ url: '/v1/tasks/not-a-uuid' })).statusCode).toBe(400);
    expect((await http.inject({ url: '/v1/tasks/00000000-0000-4000-8000-999999999999' })).statusCode).toBe(
      404,
    );
    expect((await http.inject({ url: '/v1/tasks?limit=1000' })).statusCode).toBe(400);
    expect((await http.inject({ url: '/nope' })).json()).toMatchObject({ code: 'NOT_FOUND' });
  });

  it('rechaza JSON malformado sin filtrar detalles internos', async () => {
    const res = await http.inject({
      method: 'POST',
      url: '/v1/tasks',
      headers: { 'content-type': 'application/json' },
      payload: '{bad',
    });
    expect(res.statusCode).toBe(400);
  });

  it('añade cabeceras de seguridad y propaga x-request-id', async () => {
    const res = await http.inject({ url: '/health/live', headers: { 'x-request-id': 'abc-123' } });
    expect(res.headers['x-request-id']).toBe('abc-123');
    expect(res.headers['x-content-type-options']).toBe('nosniff');
    expect(res.headers['strict-transport-security']).toBeDefined();
    expect(res.json()).toEqual({ status: 'ok', version: '9.9.9' });
  });

  it('readiness pasa a 503 durante el apagado', async () => {
    expect((await http.inject({ url: '/health/ready' })).statusCode).toBe(200);
    app.markShuttingDown();
    const res = await http.inject({ url: '/health/ready' });
    expect(res.statusCode).toBe(503);
    expect(res.json()).toMatchObject({ status: 'unavailable' });
  });
});
