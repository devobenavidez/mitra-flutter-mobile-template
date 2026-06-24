import 'dart:io';

import 'package:mason/mason.dart';

/// Tras generar el proyecto:
///  1. `flutter create` añade el andamiaje nativo (android/ios). Es NO-destructivo:
///     no pisa lib/ ni pubspec.yaml (verificado en Flutter 3.41). Solo crea lo que falta.
///  2. Borra los sobrantes del template por defecto (usamos main_dev/stg/prod, no main.dart).
///  3. Instala dependencias y corre el codegen → app lista y determinística.
///
/// Seams que quedan fuera (config por proyecto real):
///  - `flutterfire configure` (firebase_options.dart + google-services / GoogleService-Info).
///  - Push iOS: capability + APNs en Xcode.
///
/// Requisito Windows: Developer Mode activado (los plugins necesitan symlinks).
Future<void> run(HookContext context) async {
  final logger = context.logger;
  final orgName = (context.vars['org_name'] ?? 'acme').toString();

  // Package name real desde el pubspec ya generado (para que --project-name calce).
  final nameLine = File('pubspec.yaml').readAsLinesSync().firstWhere(
        (l) => l.startsWith('name:'),
        orElse: () => 'name: app',
      );
  final packageName = nameLine.split(':')[1].trim();

  Future<void> step(String label, String exe, List<String> args) async {
    final progress = logger.progress(label);
    final result = await Process.run(exe, args, runInShell: true);
    if (result.exitCode != 0) {
      progress.fail('$label (exit ${result.exitCode})');
      logger
        ..err(result.stdout.toString())
        ..err(result.stderr.toString());
      throw ProcessException(exe, args, 'Falló: $label', result.exitCode);
    }
    progress.complete(label);
  }

  // 1. Andamiaje nativo (sin pub: lo corremos nosotros después).
  await step('flutter create (nativo)', 'flutter', [
    'create',
    '--org', 'com.$orgName',
    '--project-name', packageName,
    '--platforms', 'android,ios',
    '--no-pub',
    '.',
  ]);

  // 2. Quitar los archivos por defecto que flutter create añade y que no usamos.
  for (final stray in ['lib/main.dart', 'test/widget_test.dart']) {
    final file = File(stray);
    if (file.existsSync()) {
      file.deleteSync();
      logger.detail('removido sobrante: $stray');
    }
  }

  // 3. Dependencias + codegen.
  await step('flutter pub get', 'flutter', ['pub', 'get']);
  await step('gen-l10n', 'flutter', ['gen-l10n']);
  await step('codegen (build_runner)', 'dart', ['run', 'build_runner', 'build']);
  await step('format', 'dart', ['format', '.']);

  logger
    ..success('App lista (android/ios incluidos).')
    ..info('Siguiente: corre `flutterfire configure` para habilitar Firebase.');
}
