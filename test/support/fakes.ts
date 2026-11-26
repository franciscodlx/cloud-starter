import type { BusinessMetrics, Clock, IdGenerator } from '../../src/application/ports.js';

export class FixedClock implements Clock {
  constructor(private current = new Date('2026-01-01T00:00:00.000Z')) {}
  now(): Date {
    return this.current;
  }
  advance(ms: number): void {
    this.current = new Date(this.current.getTime() + ms);
  }
}

export class SequentialIds implements IdGenerator {
  private n = 0;
  next(): string {
    this.n += 1;
    return `00000000-0000-4000-8000-${String(this.n).padStart(12, '0')}`;
  }
}

export class SpyMetrics implements BusinessMetrics {
  created = 0;
  completed = 0;
  taskCreated(): void {
    this.created += 1;
  }
  taskCompleted(): void {
    this.completed += 1;
  }
}
