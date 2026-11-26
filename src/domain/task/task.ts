import { ConflictError, ValidationError } from '../shared/domain-error.js';

export const TASK_TITLE_MAX_LENGTH = 120;

export type TaskStatus = 'pending' | 'completed';

export interface TaskSnapshot {
  readonly id: string;
  readonly title: string;
  readonly status: TaskStatus;
  readonly createdAt: Date;
  readonly completedAt: Date | null;
}

/**
 * Entidad Task. Protege sus invariantes: solo se crea/modifica a través de sus métodos,
 * nunca mutando propiedades desde fuera.
 */
export class Task {
  private constructor(private state: TaskSnapshot) {}

  static create(params: { id: string; title: string; now: Date }): Task {
    return new Task({
      id: params.id,
      title: Task.normalizeTitle(params.title),
      status: 'pending',
      createdAt: params.now,
      completedAt: null,
    });
  }

  /** Reconstruye una entidad persistida (sin revalidar reglas de creación). */
  static restore(snapshot: TaskSnapshot): Task {
    return new Task({ ...snapshot });
  }

  get id(): string {
    return this.state.id;
  }

  get isCompleted(): boolean {
    return this.state.status === 'completed';
  }

  complete(now: Date): void {
    if (this.isCompleted) {
      throw new ConflictError(`La tarea "${this.state.id}" ya está completada`);
    }
    this.state = { ...this.state, status: 'completed', completedAt: now };
  }

  toSnapshot(): TaskSnapshot {
    return { ...this.state };
  }

  private static normalizeTitle(raw: string): string {
    const title = raw.trim();
    if (title.length === 0) {
      throw new ValidationError('El título no puede estar vacío');
    }
    if (title.length > TASK_TITLE_MAX_LENGTH) {
      throw new ValidationError(`El título excede ${TASK_TITLE_MAX_LENGTH} caracteres`);
    }
    return title;
  }
}
