# Añadir una feature — {{project_name}} Mobile

Flujo design-first. La spec **siempre** antecede al código. Este es el procedimiento que
siguen los devs (y los skills `dev-mobile-*`).

## 0. Pre-requisito: el contrato existe en specs

La feature solo se implementa cuando `specs/modules/<feature>/openapi.yaml` ya está definido
y validado (eso se hace en el repo de specs, no aquí). El mobile **consume** ese contrato.

## 1. Generar el cliente y modelos del módulo

```powershell
pwsh ./scripts/bundle-module-openapi.ps1          # specs → openapi-bundled/<feature>.openapi.json
dart run build_runner build --delete-conflicting-outputs   # → lib/api/<feature>/
```

## 2. Crear el esqueleto de la feature

```powershell
pwsh ./scripts/create-feature.ps1 -FeatureName <plural>   # ej. orders
```

Genera la estructura `domain/ data/ presentation/` vacía con los archivos base. (Opcional
`-WithExample` para incluir un caso de uso de ejemplo; default = vacío, para no acumular
placeholders a medio hacer — misma regla que `create-module` del backend.)

## 3. Implementar de adentro hacia afuera

1. **domain/entities** — modela la entidad con `freezed` (independiente del DTO generado).
2. **domain/repositories** — define la interfaz (`Future<Result<...>>`).
3. **domain/usecases** — un caso de uso por operación.
4. **data/models** — mapper DTO (`lib/api`) ↔ entidad.
5. **data/datasources** — remoto (cliente generado) y local (drift, si hay cache).
6. **data/repositories** — implementa la interfaz combinando datasources.
7. **presentation/providers** — `AsyncNotifier` que consume los usecases.
8. **presentation/pages + widgets** — UI que solo lee providers.

## 4. Cablear

- Registrar la ruta en `lib/core/router/`.
- Exponer el provider del repositorio en `presentation/providers` (override de DI).

## 5. Verificar

```
dart run build_runner build --delete-conflicting-outputs
flutter analyze
flutter test
```

CI corre además el **gate de drift**: regenera bundle + codegen y exige `git diff` limpio.

> Referencia viva: la feature `items` está implementada de fábrica con las tres capas, cache
> drift, y consumo del cliente generado. Cópiala como plantilla.
