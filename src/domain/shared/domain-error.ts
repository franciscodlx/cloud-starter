/** Error base del dominio. Las capas externas lo traducen a su protocolo (HTTP, colas, etc.). */
export abstract class DomainError extends Error {
  abstract readonly code: string;

  constructor(message: string) {
    super(message);
    this.name = new.target.name;
  }
}

export class ValidationError extends DomainError {
  readonly code = 'VALIDATION_ERROR';
}

export class NotFoundError extends DomainError {
  readonly code = 'NOT_FOUND';

  constructor(entity: string, id: string) {
    super(`${entity} "${id}" no existe`);
  }
}

export class ConflictError extends DomainError {
  readonly code = 'CONFLICT';
}
