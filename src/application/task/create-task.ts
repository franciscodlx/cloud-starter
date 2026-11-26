import { Task } from '../../domain/task/task.js';
import type { TaskRepository } from '../../domain/task/task-repository.js';
import type { BusinessMetrics, Clock, IdGenerator } from '../ports.js';
import { type TaskDto, toTaskDto } from './task-dto.js';

export interface CreateTaskDeps {
  repository: TaskRepository;
  clock: Clock;
  ids: IdGenerator;
  metrics: BusinessMetrics;
}

export class CreateTask {
  constructor(private readonly deps: CreateTaskDeps) {}

  async execute(input: { title: string }): Promise<TaskDto> {
    const task = Task.create({ id: this.deps.ids.next(), title: input.title, now: this.deps.clock.now() });
    await this.deps.repository.save(task);
    this.deps.metrics.taskCreated();
    return toTaskDto(task);
  }
}
