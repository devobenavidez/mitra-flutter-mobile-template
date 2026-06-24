/// Configuración por flavor. Cada entrypoint (main_dev/stg/prod) construye un
/// [AppConfig] y lo inyecta vía Riverpod (override de [appConfigProvider]).
enum Flavor { dev, staging, prod }

class AppConfig {
  const AppConfig({
    required this.flavor,
    required this.apiBaseUrl,
    this.enableAnalytics = true,
  });

  final Flavor flavor;

  /// Base URL del backend de la constelación (`{slug}-backend`).
  final String apiBaseUrl;

  /// Permite opt-out de analytics/crash en entornos donde no se desea telemetría.
  final bool enableAnalytics;

  bool get isProd => flavor == Flavor.prod;

  String get name => switch (flavor) {
        Flavor.dev => 'dev',
        Flavor.staging => 'staging',
        Flavor.prod => 'prod',
      };
}
