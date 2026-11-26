import type { FastifyError, FastifyReply, FastifyRequest } from 'fastify';
import { ZodError } from 'zod';
import { DomainError } from '../../domain/shared/domain-error.js';

/** Respuesta de error RFC 9457 (Problem Details). */
interface Problem {
  type: string;
  title: string;
  status: number;
  detail: string;
  instance: string;
  code: string;
  requestId: string;
}

const DOMAIN_STATUS: Record<string, number> = {
  VALIDATION_ERROR: 422,
  NOT_FOUND: 404,
  CONFLICT: 409,
};

function classify(error: unknown): { status: number; code: string; detail: string } {
  if (error instanceof DomainError) {
    return { status: DOMAIN_STATUS[error.code] ?? 400, code: error.code, detail: error.message };
  }
  if (error instanceof ZodError) {
    const detail = error.issues.map((i) => `${i.path.join('.') || 'body'}: ${i.message}`).join('; ');
    return { status: 400, code: 'BAD_REQUEST', detail };
  }
  const fastifyError = error as Partial<FastifyError>;
  if (typeof fastifyError.statusCode === 'number' && fastifyError.statusCode < 500) {
    return {
      status: fastifyError.statusCode,
      code: fastifyError.code ?? 'BAD_REQUEST',
      detail: fastifyError.message ?? '',
    };
  }
  // Nunca filtrar detalles internos al cliente.
  return { status: 500, code: 'INTERNAL_ERROR', detail: 'Error interno' };
}

export function errorHandler(error: unknown, request: FastifyRequest, reply: FastifyReply): FastifyReply {
  const { status, code, detail } = classify(error);
  if (status >= 500) {
    request.log.error({ err: error }, 'unhandled error');
  } else {
    request.log.info({ code, detail }, 'request rejected');
  }
  const problem: Problem = {
    type: `https://errors.cloud-starter.dev/${code.toLowerCase()}`,
    title: code,
    status,
    detail,
    instance: request.url,
    code,
    requestId: request.id,
  };
  return reply.status(status).type('application/problem+json').send(problem);
}
