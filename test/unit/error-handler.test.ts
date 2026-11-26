import Fastify from 'fastify';
import { describe, expect, it } from 'vitest';
import { errorHandler } from '../../src/interfaces/http/error-handler.js';

describe('errorHandler', () => {
  it('oculta el detalle de errores inesperados (500)', async () => {
    const app = Fastify({ logger: false });
    app.setErrorHandler(errorHandler);
    app.get('/boom', () => {
      throw new Error('secreto interno: conexión a db-prod');
    });
    const res = await app.inject({ url: '/boom' });
    expect(res.statusCode).toBe(500);
    expect(res.json()).toMatchObject({ code: 'INTERNAL_ERROR', detail: 'Error interno' });
    expect(res.body).not.toContain('secreto');
    await app.close();
  });
});
