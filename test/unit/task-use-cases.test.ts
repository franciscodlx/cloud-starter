import { beforeEach, describe, expect, it } from 'vitest';
import { CompleteTask, CreateTask, GetTask, ListTasks } from '../../src/application/task/index.js';
import { ConflictError, NotFoundError } from '../../src/domain/shared/domain-error.js';
import { InMemoryTaskRepository } from '../../src/infrastructure/persistence/in-memory-task-repository.js';
import { FixedClock, SequentialIds, SpyMetrics } from '../support/fakes.js';

describe('casos de uso de Task', () => {
  let repository: InMemoryTaskRepository;
  let clock: FixedClock;
  let metrics: SpyMetrics;
  let createTask: CreateTask;

  beforeEach(() => {
    repository = new InMemoryTaskRepository();
    clock = new FixedClock();
    metrics = new SpyMetrics();
    createTask = new CreateTask({ repository, clock, ids: new SequentialIds(), metrics });
  });

  it('CreateTask persiste y emite métrica', async () => {
    const dto = await createTask.execute({ title: 'Primera' });
    expect(dto).toMatchObject({ title: 'Primera', status: 'pending', createdAt: '2026-01-01T00:00:00.000Z' });
    expect(await repository.findById(dto.id)).not.toBeNull();
    expect(metrics.created).toBe(1);
  });

  it('GetTask devuelve la tarea o NotFound', async () => {
    const { id } = await createTask.execute({ title: 'x' });
    const getTask = new GetTask(repository);
    await expect(getTask.execute({ id })).resolves.toMatchObject({ id });
    await expect(getTask.execute({ id: 'nope' })).rejects.toBeInstanceOf(NotFoundError);
  });

  it('ListTasks pagina en orden de creación', async () => {
    for (const title of ['a', 'b', 'c']) {
      await createTask.execute({ title });
      clock.advance(1000);
    }
    const page = await new ListTasks(repository).execute({ limit: 2, offset: 1 });
    expect(page.total).toBe(3);
    expect(page.items.map((t) => t.title)).toEqual(['b', 'c']);
  });

  it('CompleteTask completa, mide y no permite repetir', async () => {
    const { id } = await createTask.execute({ title: 'x' });
    clock.advance(60_000);
    const completeTask = new CompleteTask({ repository, clock, metrics });
    const dto = await completeTask.execute({ id });
    expect(dto).toMatchObject({ status: 'completed', completedAt: '2026-01-01T00:01:00.000Z' });
    expect(metrics.completed).toBe(1);
    await expect(completeTask.execute({ id })).rejects.toBeInstanceOf(ConflictError);
    await expect(completeTask.execute({ id: 'nope' })).rejects.toBeInstanceOf(NotFoundError);
  });
});
