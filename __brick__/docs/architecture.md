# {{project_name}} Mobile — Arquitectura

> App Flutter generada por el pack mobile de Mitra. **Clean Architecture por feature**,
> alineada 1:1 con el backend hexagonal de la constelación. El contrato de API vive en
> el submódulo `specs/` (design-first) y **precede al código**.

---

## 1. Principios

1. **Design-first.** El contrato OpenAPI de cada módulo vive en `specs/modules/<m>/openapi.yaml`
   (submódulo read-only). Los modelos y el cliente HTTP se **generan**, no se escriben a mano.
2. **Regla de dependencias.** `presentation → domain ← data`. El dominio no conoce Flutter,
   Dio, drift ni Firebase. Las capas externas dependen del dominio, nunca al revés.
3. **Feature-first.** Cada módulo de negocio es una carpeta autocontenida en `lib/features/`
   con sus tres capas. El código compartido vive en `lib/core/` (≈ SharedKernel del backend).
4. **Determinismo.** `flutter pub get` + `build_runner` reproducen exactamente los artefactos
   generados. CI falla si hay drift entre `specs/` y `lib/api/`.

---

## 2. Capas

```
lib/
├── core/            # SharedKernel mobile: infra transversal, sin lógica de negocio
│   ├── config/      # AppConfig, flavors (dev/stg/prod), lectura de --dart-define
│   ├── network/     # Dio, interceptores (auth bearer, refresh, logging), ApiClient base
│   ├── error/       # Failure (sealed), mapeo Problem Details RFC 7807 → Failure
│   ├── auth/        # AuthController, Google OAuth → backend login, TokenManager
│   ├── storage/     # secure storage (tokens) + AppDatabase (drift) base
│   ├── push/        # Firebase Cloud Messaging: permisos, token, handlers fg/bg
│   ├── analytics/   # AnalyticsService + CrashReporter (Firebase), con opt-out
│   ├── router/      # go_router + redirect guard de auth
│   ├── i18n/        # flutter_localizations + ARB (es/en)
│   └── di/          # ProviderScope raíz, overrides, providers globales
├── api/             # GENERADO desde specs/ (swagger_dart_code_generator). NO EDITAR.
├── shared/          # widgets reutilizables + theme
├── features/
│   └── items/       # golden-path (espeja el módulo Items del backend)
│       ├── domain/        # entities (freezed) · repositories (abstract) · usecases
│       ├── data/          # datasources (remote=api, local=drift) · models/mappers · repo impl
│       └── presentation/  # providers (Riverpod) · pages · widgets
└── main_{dev,stg,prod}.dart
```

### Responsabilidad por capa (dentro de una feature)

| Capa | Contiene | Depende de | Equivalente backend |
|---|---|---|---|
| **domain** | entidades de negocio (freezed), interfaces de repositorio, casos de uso | nada (puro Dart) | Domain + Application (puertos) |
| **data** | implementación de repositorios, datasources remote/local, mappers DTO↔entidad | domain, `lib/api`, `lib/core` | Infrastructure + DTOs |
| **presentation** | providers Riverpod (estado), páginas, widgets | domain, `lib/core` | (no aplica — UI) |

---

## 3. Alineación con el backend (constelación Mitra)

Esta app consume el **mismo contrato** que implementa el backend. Correspondencias:

| Backend (.NET hexagonal) | {{project_name}} Mobile |
|---|---|
| Módulo `Items` | feature `items` |
| DTOs generados por NSwag | `lib/api/` generado por swagger_dart_code_generator |
| `SharedKernel` | `lib/core/` |
| `ProblemDetailsFactory` (RFC 7807) | `core/error` mapea Problem Details → `Failure` |
| Queries (Dapper) / Commands (EF) | usecases (domain) + datasources (data) |
| Gates de drift (bundle, nswag) en CI | gates de drift (bundle, codegen) en CI |
| PK `Guid.CreateVersion7()` | `uuid` v7 (paquete `uuid`) |
| Errores RFC 7807 (`type,title,status,detail,errorCode`) | `Failure` tipado desde el mismo esquema |

---

## 4. Flujo OpenAPI (design-first, espeja el loop NSwag del backend)

```
specs/modules/items/openapi.yaml          ← SOT del contrato (submódulo, read-only)
   │  npx @redocly/cli bundle              ← MISMO bundler que el backend
   ▼
openapi-bundled/items.openapi.json         ← $refs resueltas, nombres preservados (commiteado)
   │  dart run build_runner build          ← swagger_dart_code_generator
   ▼
lib/api/items/…  (modelos + cliente)       ← regenerable; NUNCA editar a mano
```

- **Generación compartida**: `specs/shared/schemas.yaml` produce los tipos comunes
  (`PaginatedResponse`, `ProblemDetails`, …) reutilizados por todas las features.
- **Por módulo**: cada feature consume su `items.openapi.json` bundleado.
- **Gate de drift en CI**: `bundle` + `build_runner` + `git diff --exit-code` — imposible
  mergear con `specs/` y `lib/api/` desincronizados (equivalente a los gates del backend).

El dato crudo (`lib/api`) **no cruza** hacia presentation: el datasource remoto lo expone, el
repositorio lo mapea a entidades de dominio (freezed). La UI solo ve entidades de dominio.

---

## 5. Estado y navegación

- **Riverpod** es el contenedor de DI y de estado. Estado asíncrono con `AsyncNotifier` /
  `AsyncNotifierProvider`; el `repository` se inyecta vía provider y se sobre-escribe en tests.
- **go_router** declara las rutas; un `redirect` lee el `AuthController` para proteger rutas.
- Regla: la UI nunca llama a un datasource ni a `lib/api` directamente — solo a providers que
  envuelven usecases/repositorios.

---

## 6. Errores

`core/error/failure.dart` define una jerarquía `sealed` (`NetworkFailure`, `ValidationFailure`,
`AuthFailure`, `ServerFailure`, `UnknownFailure`). El interceptor de Dio captura las respuestas
RFC 7807 del backend (`type,title,status,detail,errorCode`, + `traceId/timestamp/domain` cuando
existen) y las traduce a `Failure`. Los repositorios devuelven `Result<T, Failure>` (o lanzan
`Failure` capturado por el provider). La UI mapea `Failure` a mensajes localizados (ARB).

---

## 7. Config, flavors y secretos

- Tres entrypoints: `main_dev.dart`, `main_stg.dart`, `main_prod.dart` → cada uno fija el
  `AppConfig` (base URL, flavor, flags). Build: `flutter build apk --flavor dev -t lib/main_dev.dart`.
- Secretos por `--dart-define` / `--dart-define-from-file`. **Nunca** se commitean tokens.
- Tokens de sesión en `flutter_secure_storage` (Keychain/Keystore), nunca en SharedPreferences.

---

## 8. Comandos

| Acción | Comando |
|---|---|
| Build | `flutter build apk --flavor dev -t lib/main_dev.dart` |
| Test | `flutter test` |
| Lint | `flutter analyze` |
| Format | `dart format .` |
| Bundle OpenAPI | `pwsh ./scripts/bundle-module-openapi.ps1` |
| Codegen | `dart run build_runner build --delete-conflicting-outputs` |

Ver `docs/conventions.md` (naming, estructura) y `docs/adding-a-feature.md` (paso a paso),
y `docs/adr/` para el porqué de cada decisión estructural.
