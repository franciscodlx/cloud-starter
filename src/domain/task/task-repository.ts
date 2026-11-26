import type { Task } from './task.js';

/** Puerto de salida: el dominio define el contrato, la infraestructura lo implementa. */
export interface TaskRepository {
  save(task: Task): Promise<void>;
  findById(id: string): Promise<Task | null>;
  list(params: { limit: number; offset: number }): Promise<{ items: Task[]; total: number }>;
}
