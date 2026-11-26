import type { FastifyInstance } from 'fastify';
import { z } from 'zod';
import type { CompleteTask, CreateTask, GetTask, ListTasks } from '../../../application/task/index.js';

export interface TaskUseCases {
  createTask: CreateTask;
  getTask: GetTask;
  listTasks: ListTasks;
  completeTask: CompleteTask;
}

// Validación de entrada en el borde: el adaptador HTTP traduce/valida, el dominio decide reglas.
const CreateBody = z.object({ title: z.string() }).strict();
const IdParams = z.object({ id: z.uuid() });
const ListQuery = z.object({
  limit: z.coerce.number().int().min(1).max(100).default(20),
  offset: z.coerce.number().int().min(0).default(0),
});

export function taskRoutes(app: FastifyInstance, useCases: TaskUseCases): void {
  app.post('/v1/tasks', async (request, reply) => {
    const body = CreateBody.parse(request.body);
    const task = await useCases.createTask.execute(body);
    return reply.status(201).header('location', `/v1/tasks/${task.id}`).send(task);
  });

  app.get('/v1/tasks', async (request) => useCases.listTasks.execute(ListQuery.parse(request.query)));

  app.get('/v1/tasks/:id', async (request) => useCases.getTask.execute(IdParams.parse(request.params)));

  app.post('/v1/tasks/:id/complete', async (request) =>
    useCases.completeTask.execute(IdParams.parse(request.params)),
  );
}
