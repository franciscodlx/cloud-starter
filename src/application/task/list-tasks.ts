import type { TaskRepository } from '../../domain/task/task-repository.js';
import { type TaskDto, toTaskDto } from './task-dto.js';

export interface Page<T> {
  items: T[];
  total: number;
  limit: number;
  offset: number;
}

export class ListTasks {
  constructor(private readonly repository: TaskRepository) {}

  async execute(input: { limit: number; offset: number }): Promise<Page<TaskDto>> {
    const { items, total } = await this.repository.list(input);
    return { items: items.map(toTaskDto), total, limit: input.limit, offset: input.offset };
  }
}
