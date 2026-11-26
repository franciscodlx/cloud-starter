import { NotFoundError } from '../../domain/shared/domain-error.js';
import type { TaskRepository } from '../../domain/task/task-repository.js';
import { type TaskDto, toTaskDto } from './task-dto.js';

export class GetTask {
  constructor(private readonly repository: TaskRepository) {}

  async execute(input: { id: string }): Promise<TaskDto> {
    const task = await this.repository.findById(input.id);
    if (!task) {
      throw new NotFoundError('Task', input.id);
    }
    return toTaskDto(task);
  }
}
