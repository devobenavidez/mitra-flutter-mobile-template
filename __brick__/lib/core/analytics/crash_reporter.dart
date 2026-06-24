import 'dart:async';

import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

/// Configura Crashlytics como sink de errores de Flutter y de la zona async.
/// Se llama desde `bootstrap.dart`. Respeta [enabled] (opt-out por flavor/config).
class CrashReporter {
  static Future<void> install({required bool enabled}) async {
    await FirebaseCrashlytics.instance
        .setCrashlyticsCollectionEnabled(enabled && !kDebugMode);

    if (!enabled) return;

    FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;
    PlatformDispatcher.instance.onError = (error, stack) {
      unawaited(
        FirebaseCrashlytics.instance.recordError(error, stack, fatal: true),
      );
      return true;
    };
  }
}
