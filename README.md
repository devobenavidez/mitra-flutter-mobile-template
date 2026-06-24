# flutter-mobile-template — Pack mobile de Mitra

Brick [Mason](https://github.com/felangel/mason) que genera el repo `{project}-mobile` de una
constelación Mitra: una app **Flutter** con **Clean Architecture por feature**, **Riverpod**,
cliente **OpenAPI generado** desde `specs/` (design-first), **Dio**, **drift** (cache/offline),
**Firebase** (FCM + Crashlytics + Analytics), **go_router** y **freezed**.

Es el equivalente móvil del pack backend `hexagonal-dotnet-template`. Se incorpora a Mitra como
submódulo `packs/mobile-flutter` pineado a tag (ver `Mitra/docs/template-contract.md`).

## Estructura del pack

```
flutter-mobile-template/
├── brick.yaml                # variables del brick (project_name, org_name, …)
├── mitra.template.yaml       # contrato máquina para Mitra (role: mobile, engine: mason)
├── hooks/                    # post_gen.dart: pub get + build_runner + format + analyze
└── __brick__/                # plantilla del proyecto generado (con {{mustache}})
    ├── docs/                 # architecture.md, conventions.md, adding-a-feature.md, adr/
    ├── lib/                  # core/ + api/ (gen) + shared/ + features/items/ + main_*.dart
    ├── test/
    ├── scripts/              # bundle-module-openapi.ps1, create-feature.ps1
    ├── .github/workflows/    # analyze + test + build + gate de drift
    └── pubspec.yaml
```

### Scaffolding nativo (estrategia híbrida)

El brick versiona solo la capa Dart/config. Las carpetas nativas (`android/`, `ios/`)
las añade el `hooks/post_gen.dart` corriendo `flutter create --org com.<org> ...`, que es
**no-destructivo** (no pisa `lib/` ni `pubspec.yaml`; verificado en Flutter 3.41). El hook
luego borra los sobrantes del template por defecto (`lib/main.dart`, `test/widget_test.dart`,
porque usamos `main_dev/stg/prod`) y corre `pub get` + `gen-l10n` + `build_runner` + `format`.

> **Windows:** los plugins de Flutter pueden requerir Developer Mode (symlinks).
> **Firebase:** tras generar, corre `flutterfire configure` (seam por proyecto).

## Uso (manual)

```bash
dart pub global activate mason_cli
mason add mitra_mobile --path .
mason make mitra_mobile -o ../anubis-mobile \
  --project_name Anubis --org_name kynetra --org_display Kynetra \
  --description "Anubis mobile app" --default_language es --on-conflict overwrite
```

## Uso (orquestado por Mitra)

Mitra lee `mitra.template.yaml` y resuelve los placeholders desde `.mitra-answers.yml`. No invocar
a mano en ese flujo.

## Decisiones

Ver `__brick__/docs/adr/0001-mobile-stack.md` (stack congelado 2026-06-16) y
`__brick__/docs/architecture.md`.

## Primera ejecución del proyecto generado

Estos pasos aplican a cualquier proyecto generado desde este template.

### Requisitos previos

| Herramienta | Versión mínima | Verificar |
|---|---|---|
| Flutter (stable) | 3.41 | `flutter --version` |
| Dart | 3.11 | `dart --version` |
| Node.js | cualquier LTS | `node --version` |
| Firebase CLI | cualquiera | `firebase --version` |
| FlutterFire CLI | cualquiera | `flutterfire --version` |

Instalar herramientas faltantes:

```powershell
# Firebase CLI
npm install -g firebase-tools

# FlutterFire CLI
dart pub global activate flutterfire_cli

# Agregar el bin de pub al PATH (solo una vez en Windows)
$pubCacheBin = "$env:LOCALAPPDATA\Pub\Cache\bin"
[Environment]::SetEnvironmentVariable("Path", $env:Path + ";$pubCacheBin", [EnvironmentVariableTarget]::User)
$env:Path += ";$pubCacheBin"
```

### 1. Instalar dependencias

```bash
flutter pub get
```

### 2. Generar código

```bash
dart run build_runner build --delete-conflicting-outputs
```

### 3. Configurar Firebase (seam por proyecto)

Los archivos de Firebase (`firebase_options.dart`, `google-services.json`, `GoogleService-Info.plist`) están en `.gitignore` — cada desarrollador los genera localmente apuntando al proyecto Firebase de su constelación.

Se necesita un proyecto Firebase por ambiente (dev, staging, prod):

```bash
# Login (solo la primera vez)
firebase login

# Configurar para desarrollo (reemplaza <firebase-project-id> con el ID real)
flutterfire configure --project=<firebase-project-id>
```

Seleccionar `android` e `ios` cuando lo pregunte y presionar Enter. Esto genera `lib/firebase_options.dart` y los archivos nativos necesarios.

> El README del proyecto generado debe documentar los Firebase Project IDs de cada ambiente.

### 4. Correr la app

```bash
flutter run -t lib/main_dev.dart
```

### Nota sobre la primera compilación en Windows

La primera vez tarda entre 10 y 30 minutos porque Gradle descarga el NDK de Android (~1GB) y compila las dependencias nativas de Firebase. Las siguientes compilaciones son rápidas. Para acelerar, excluir `~/.gradle` y la carpeta `build/` del antivirus.

## Estado

`v0.1.0` — en construcción. Golden-path `items` espejando el módulo `Items` del backend.
