import { NotFoundError } from '../../domain/shared/domain-error.js';
import type { TaskRepository } from '../../domain/task/task-repository.js';
import type { BusinessMetrics, Clock } from '../ports.js';
import { type TaskDto, toTaskDto } from './task-dto.js';

export interface CompleteTaskDeps {
  repository: TaskRepository;
  clock: Clock;
  metrics: BusinessMetrics;
}

export class CompleteTask {
  constructor(private readonly deps: CompleteTaskDeps) {}

  async execute(input: { id: string }): Promise<TaskDto> {
    const task = await this.deps.repository.findById(input.id);
    if (!task) {
      throw new NotFoundError('Task', input.id);
    }
    task.complete(this.deps.clock.now());
    await this.deps.repository.save(task);
    this.deps.metrics.taskCompleted();
    return toTaskDto(task);
  }
}
