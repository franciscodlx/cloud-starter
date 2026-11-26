# ADR-0004: Autenticación CI/CD por OIDC, sin secretos de nube

- Estado: aceptado
- Fecha: 2026-11-26

## Decisión
GitHub Actions obtiene credenciales efímeras mediante federación OIDC:
- **Plan**: identidad de solo lectura, válida únicamente para `pull_request` y `main`.
- **Deploy**: identidad válida solo dentro de un GitHub Environment (`dev` o `prod`), que añade reglas de aprobación y restricción de ramas y tags.

En el repo no se guarda ninguna access key ni client secret. El único secreto es `SONAR_TOKEN`.

## Consecuencias
- (+) No hay rotación de claves ni riesgo de fuga de credenciales de larga duración.
- (−) El bootstrap necesita un administrador una sola vez.
