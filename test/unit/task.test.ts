import { describe, expect, it } from 'vitest';
import { ConflictError, ValidationError } from '../../src/domain/shared/domain-error.js';
import { TASK_TITLE_MAX_LENGTH, Task } from '../../src/domain/task/task.js';

const now = new Date('2026-01-01T00:00:00.000Z');

describe('Task', () => {
  it('se crea pendiente y con el título normalizado', () => {
    const task = Task.create({ id: 't1', title: '  Escribir ADR  ', now });
    expect(task.toSnapshot()).toEqual({
      id: 't1',
      title: 'Escribir ADR',
      status: 'pending',
      createdAt: now,
      completedAt: null,
    });
  });

  it.each(['', '   '])('rechaza títulos vacíos (%j)', (title) => {
    expect(() => Task.create({ id: 't1', title, now })).toThrow(ValidationError);
  });

  it('rechaza títulos demasiado largos', () => {
    expect(() => Task.create({ id: 't1', title: 'x'.repeat(TASK_TITLE_MAX_LENGTH + 1), now })).toThrow(
      ValidationError,
    );
  });

  it('se completa una sola vez', () => {
    const task = Task.create({ id: 't1', title: 'a', now });
    const later = new Date(now.getTime() + 1000);
    task.complete(later);
    expect(task.isCompleted).toBe(true);
    expect(task.toSnapshot().completedAt).toEqual(later);
    expect(() => {
      task.complete(later);
    }).toThrow(ConflictError);
  });

  it('los snapshots no exponen estado mutable', () => {
    const task = Task.create({ id: 't1', title: 'a', now });
    const snap = task.toSnapshot() as { title: string };
    snap.title = 'hack';
    expect(task.toSnapshot().title).toBe('a');
  });
});
