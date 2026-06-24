# {{project_name}} Mobile — Convenciones

## Naming

| Elemento | Convención | Ejemplo |
|---|---|---|
| Carpeta de feature | `snake_case`, **plural** | `features/items/` |
| Entidad de dominio | `PascalCase`, **singular** | `Item` |
| Archivo Dart | `snake_case` | `item_repository.dart` |
| Clase | `PascalCase` | `ItemRepositoryImpl` |
| Provider Riverpod | `lowerCamelCase` + sufijo `Provider` | `itemsListProvider` |
| Usecase | verbo + sustantivo, `PascalCase` | `GetItems`, `GetItemById` |
| Datasource remoto | `<Feature>RemoteDataSource` | `ItemsRemoteDataSource` |
| Datasource local | `<Feature>LocalDataSource` | `ItemsLocalDataSource` |
| Test | espejo del archivo + `_test.dart` | `item_repository_impl_test.dart` |

> Regla heredada de la constelación: **feature en plural, entidad en singular** (igual que el
> backend: módulo `Items`, entidad `Item`).

## Estructura de una feature

```
features/<feature>/
├── domain/
│   ├── entities/<entity>.dart            # freezed, sin dependencias externas
│   ├── repositories/<feature>_repository.dart   # interfaz abstracta
│   └── usecases/<verb>_<noun>.dart       # un caso de uso = una clase callable
├── data/
│   ├── datasources/<feature>_remote_data_source.dart   # usa lib/api generado
│   ├── datasources/<feature>_local_data_source.dart    # usa drift (cache)
│   ├── models/<entity>_mapper.dart       # DTO (lib/api) ↔ entidad de dominio
│   └── repositories/<feature>_repository_impl.dart
└── presentation/
    ├── providers/<feature>_providers.dart   # AsyncNotifier + provider del repo
    ├── pages/<feature>_page.dart
    └── widgets/
```

## Reglas de dependencia (las verifica el lint + revisión)

- `domain/` **no importa** Flutter, Dio, drift, Firebase ni `lib/api`. Solo Dart puro.
- `presentation/` **no importa** `data/` ni `lib/api`: habla con `domain` vía providers.
- `data/` es el único que importa `lib/api` (DTOs generados) y los mapea a entidades.
- `lib/api/` es **generado** — cualquier edición manual se pierde en el próximo `build_runner`.

## Codegen (build_runner)

Generan código: `freezed`, `json_serializable`, `riverpod_generator` (si se usa), `drift_dev`,
`swagger_dart_code_generator`. Tras tocar specs o anotaciones:

```
dart run build_runner build --delete-conflicting-outputs
```

Los `*.g.dart` / `*.freezed.dart` se **commitean** (compila standalone y CI valida drift).

## IDs y fechas

- IDs: `uuid` **v7** (`const Uuid().v7()`) — mismo esquema que backend/web.
- Fechas: UTC en transporte; conversión a local solo en presentation.

## Tests

- `flutter test`; mocks con `mocktail`. Cada repo/usecase con test de unidad.
- Providers se testean sobreescribiendo el repositorio con un override en `ProviderContainer`.
- Threshold de cobertura definido en CI (ver `.github/workflows/`).
