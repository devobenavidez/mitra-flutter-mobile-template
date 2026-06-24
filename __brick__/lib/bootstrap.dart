import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:{{project_name.snakeCase()}}/app.dart';
import 'package:{{project_name.snakeCase()}}/core/analytics/crash_reporter.dart';
import 'package:{{project_name.snakeCase()}}/core/config/app_config.dart';
import 'package:{{project_name.snakeCase()}}/core/di/providers.dart';
import 'package:{{project_name.snakeCase()}}/core/push/push_service.dart';

/// Arranque común a todos los flavors. Cada `main_*.dart` construye su [AppConfig]
/// y lo inyecta como override del [appConfigProvider].
///
/// Seam Firebase: corre `flutterfire configure` en el proyecto generado para
/// producir `firebase_options.dart` y los archivos nativos (google-services.json
/// / GoogleService-Info.plist). Sin eso, `Firebase.initializeApp` falla.
Future<void> bootstrap(AppConfig config) async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp();
  await CrashReporter.install(enabled: config.enableAnalytics);
  await PushService().init();

  runApp(
    ProviderScope(
      overrides: [appConfigProvider.overrideWithValue(config)],
      child: const App(),
    ),
  );
}
