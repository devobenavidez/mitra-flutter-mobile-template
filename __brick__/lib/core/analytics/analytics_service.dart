import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:{{project_name.snakeCase()}}/core/config/app_config.dart';
import 'package:{{project_name.snakeCase()}}/core/di/providers.dart';

/// Fachada de analytics. Respeta el opt-out de [AppConfig.enableAnalytics]:
/// si está desactivado, las llamadas son no-op.
class AnalyticsService {
  AnalyticsService({required this.enabled})
      : _analytics = FirebaseAnalytics.instance;

  final bool enabled;
  final FirebaseAnalytics _analytics;

  Future<void> logEvent(String name, {Map<String, Object>? params}) async {
    if (!enabled) return;
    await _analytics.logEvent(name: name, parameters: params);
  }

  Future<void> logScreen(String screen) async {
    if (!enabled) return;
    await _analytics.logScreenView(screenName: screen);
  }
}

final analyticsServiceProvider = Provider<AnalyticsService>((ref) {
  final config = ref.watch(appConfigProvider);
  return AnalyticsService(enabled: config.enableAnalytics);
});
