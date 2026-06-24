import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:{{project_name.snakeCase()}}/core/auth/auth_controller.dart';
import 'package:{{project_name.snakeCase()}}/core/config/app_config.dart';
import 'package:{{project_name.snakeCase()}}/core/network/dio_client.dart';
import 'package:{{project_name.snakeCase()}}/core/storage/app_database.dart';
import 'package:{{project_name.snakeCase()}}/core/storage/secure_token_store.dart';

/// Config del flavor. Se SOBREESCRIBE en cada entrypoint (main_dev/stg/prod);
/// fuera de ese override lanzar es intencional (no debe usarse sin flavor).
final appConfigProvider = Provider<AppConfig>((ref) {
  throw UnimplementedError('appConfigProvider debe sobreescribirse en main_*.dart');
});

final secureStorageProvider = Provider<FlutterSecureStorage>(
  (ref) => const FlutterSecureStorage(),
);

final secureTokenStoreProvider = Provider<SecureTokenStore>(
  (ref) => SecureTokenStore(ref.watch(secureStorageProvider)),
);

/// Dio compartido por todos los datasources remotos. El refresh se delega al
/// [AuthController] (que usa un Dio crudo aparte, evitando recursión).
final dioProvider = Provider<Dio>((ref) {
  final config = ref.watch(appConfigProvider);
  final tokenStore = ref.watch(secureTokenStoreProvider);
  return buildAppDio(
    baseUrl: config.apiBaseUrl,
    tokenStore: tokenStore,
    onRefresh: () => ref.read(authControllerProvider.notifier).refresh(),
  );
});

/// BD local (drift) compartida. Se cierra con el ciclo de vida del provider.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});
