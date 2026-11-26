# ADR-0001: Arquitectura hexagonal en la aplicación

- Estado: aceptado
- Fecha: 2026-11-26

## Contexto
El servicio debe correr en varias nubes y poder cambiar de persistencia, telemetría o transporte sin reescribir la lógica de negocio.

## Decisión
Usamos puertos y adaptadores con cuatro capas (`domain`, `application`, `infrastructure`, `interfaces`), DI manual en un composition root y la regla de dependencias aplicada por ESLint.

## Consecuencias
- (+) El dominio y los casos de uso se testean sin infraestructura (tests en milisegundos).
- (+) Los adaptadores específicos de cada nube quedan aislados.
- (−) Hay más archivos e indirección que en un CRUD plano; se acepta por ser una plantilla de base.
