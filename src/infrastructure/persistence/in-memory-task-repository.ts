import { Task, type TaskSnapshot } from '../../domain/task/task.js';
import type { TaskRepository } from '../../domain/task/task-repository.js';

/**
 * Adaptador en memoria. Sirve para tests y desarrollo; en producción se sustituye por un
 * adaptador real (DynamoDB, Cosmos DB, Postgres…) que implemente el mismo puerto.
 * Guarda snapshots para que nadie fuera del repositorio comparta referencias mutables.
 */
export class InMemoryTaskRepository implements TaskRepository {
  private readonly rows = new Map<string, TaskSnapshot>();

  save(task: Task): Promise<void> {
    this.rows.set(task.id, task.toSnapshot());
    return Promise.resolve();
  }

  findById(id: string): Promise<Task | null> {
    const row = this.rows.get(id);
    return Promise.resolve(row ? Task.restore(row) : null);
  }

  list({ limit, offset }: { limit: number; offset: number }): Promise<{ items: Task[]; total: number }> {
    const all = [...this.rows.values()].sort((a, b) => a.createdAt.getTime() - b.createdAt.getTime());
    return Promise.resolve({
      items: all.slice(offset, offset + limit).map((r) => Task.restore(r)),
      total: all.length,
    });
  }

  /** Para readiness: un adaptador real haría ping a su backend. */
  ping(): Promise<boolean> {
    return Promise.resolve(true);
  }
}
