# ADR 0001 — Stack y arquitectura del pack mobile

- **Estado:** Aceptado
- **Fecha:** 2026-06-16
- **Contexto:** Pack mobile de la constelación Mitra. Debe cumplir el contrato de integración
  (`Mitra/docs/template-contract.md`): consumir `specs/` como submódulo read-only, generar
  cliente OpenAPI design-first, errores RFC 7807, UUID v7, auth JWT vía Google OAuth, y estar
  **lo más alineado posible al backend hexagonal** sin romper la idiomática Flutter.

Este ADR consolida las seis decisiones estructurales. Cada sección es independiente.

---

## 1. State management → **Riverpod**

- **Decisión:** Riverpod (`AsyncNotifier`) como contenedor de estado y DI.
- **Por qué:** menos boilerplate que Bloc, DI integrada y testeable (overrides en
  `ProviderContainer`), independiente del árbol de widgets. El placeholder previo de SVP ya
  lo insinuaba.
- **Alternativa descartada:** Bloc — mapea conceptualmente al CQRS del backend (eventos→estados)
  pero impone más ceremonia; no aporta sobre Riverpod para este caso.

## 2. Arquitectura → **Clean Architecture por feature**

- **Decisión:** cada feature con `domain/ data/ presentation/`; regla `presentation → domain ← data`.
- **Por qué:** espeja el layering del backend (Domain/Application/Infrastructure), regla de
  dependencias clara y verificable, dominio testeable sin Flutter. Requisito explícito de
  "alineación con el backend".
- **Alternativa descartada:** Feature-first MVVM ligero (sin capa domain) — menos boilerplate
  pero rompe el paralelismo con el backend.

## 3. Cliente API → **swagger_dart_code_generator** desde /specs

- **Decisión:** generar modelos + cliente con `swagger_dart_code_generator` (build_runner)
  desde `specs/modules/<m>/openapi.yaml`, bundleado con el **mismo `@redocly/cli`** que el backend.
- **Por qué:** Dart-nativo, sin toolchain Java/Docker; es el equivalente móvil del loop NSwag.
  Reusar redocly mantiene el bundle idéntico entre backend y mobile. Gate de drift en CI.
- **Alternativas descartadas:** `openapi-generator` (requiere Java/Docker en el post_gen);
  modelos a mano + Dio manual (menos determinístico).

## 4. Cache/offline → **drift**

- **Decisión:** drift (SQLite tipado) para el datasource local.
- **Por qué:** SQL relacional con migraciones versionadas — lo más cercano al EF Core/Dapper
  del backend; modelo de datos consistente con el dominio relacional.
- **Alternativa descartada:** isar (NoSQL) — más rápido y menos boilerplate, pero modelo
  distinto al backend y futuro de mantenimiento menos claro.

## 5. Push + analytics + crash → **Firebase consolidado**

- **Decisión:** Firebase Cloud Messaging (push) + Crashlytics (crash) + Analytics, un solo SDK.
- **Por qué:** push ya implica Firebase; consolidar reduce dependencias y configuración.
  La capa `core/analytics` y `core/push` abstrae el SDK para permitir opt-out y futuros swaps.
- **Alternativa descartada:** Sentry (mejor DX de crash) — añade un segundo servicio/SDK.

## 6. HTTP + modelo de error → **Dio + Failure (RFC 7807)**

- **Decisión:** Dio con interceptores (bearer JWT, refresh, logging). Las respuestas RFC 7807
  del backend se mapean a una jerarquía `sealed Failure` en `core/error`.
- **Por qué:** Dio tiene el modelo de interceptores necesario para auth/refresh; el `Failure`
  tipado espeja la `ProblemDetailsFactory` del backend y unifica el manejo de errores en la UI.
- **Complementos:** go_router (navegación + guard), freezed + json_serializable (modelos),
  flutter_secure_storage (tokens), uuid v7 (IDs), very_good_analysis (lints), flavors dev/stg/prod.
