/** Puertos técnicos que la capa de aplicación necesita. Se inyectan para mantener los casos de uso puros y testeables. */
export interface Clock {
  now(): Date;
}

export interface IdGenerator {
  next(): string;
}

/** Métricas de negocio desacopladas del proveedor (OpenTelemetry, StatsD, etc.). */
export interface BusinessMetrics {
  taskCreated(): void;
  taskCompleted(): void;
}
