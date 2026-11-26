import type { Task, TaskStatus } from '../../domain/task/task.js';

/** DTO de salida: forma estable que expone la aplicación, independiente de la entidad. */
export interface TaskDto {
  id: string;
  title: string;
  status: TaskStatus;
  createdAt: string;
  completedAt: string | null;
}

export function toTaskDto(task: Task): TaskDto {
  const s = task.toSnapshot();
  return {
    id: s.id,
    title: s.title,
    status: s.status,
    createdAt: s.createdAt.toISOString(),
    completedAt: s.completedAt?.toISOString() ?? null,
  };
}
