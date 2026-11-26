import { metrics } from '@opentelemetry/api';
import type { BusinessMetrics } from '../../application/ports.js';

/** Adaptador del puerto BusinessMetrics sobre la API de métricas de OpenTelemetry. */
export class OtelBusinessMetrics implements BusinessMetrics {
  private readonly meter = metrics.getMeter('cloud-starter.business');
  private readonly created = this.meter.createCounter('tasks.created', { description: 'Tareas creadas' });
  private readonly completed = this.meter.createCounter('tasks.completed', {
    description: 'Tareas completadas',
  });

  taskCreated(): void {
    this.created.add(1);
  }

  taskCompleted(): void {
    this.completed.add(1);
  }
}
