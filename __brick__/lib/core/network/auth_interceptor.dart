import 'package:dio/dio.dart';
import 'package:{{project_name.snakeCase()}}/core/storage/secure_token_store.dart';

/// Inyecta el bearer token en cada request y, ante un 401, intenta refrescar
/// el token UNA vez antes de reintentar. Si el refresh falla, propaga el 401
/// (el AuthController lo observa y cierra sesión).
class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required SecureTokenStore tokenStore,
    required Dio dio,
    required Future<bool> Function() onRefresh,
  })  : _tokenStore = tokenStore,
        _dio = dio,
        _onRefresh = onRefresh;

  final SecureTokenStore _tokenStore;
  final Dio _dio;

  /// Devuelve true si el refresh tuvo éxito (y dejó un nuevo access token guardado).
  final Future<bool> Function() _onRefresh;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _tokenStore.readAccessToken();
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final isUnauthorized = err.response?.statusCode == 401;
    final alreadyRetried = err.requestOptions.extra['__retried'] == true;

    if (!isUnauthorized || alreadyRetried) {
      return handler.next(err);
    }

    final refreshed = await _onRefresh();
    if (!refreshed) {
      return handler.next(err);
    }

    // Reintenta el request original con el nuevo token.
    final token = await _tokenStore.readAccessToken();
    final options = err.requestOptions
      ..headers['Authorization'] = 'Bearer $token'
      ..extra['__retried'] = true;

    try {
      final response = await _dio.fetch<dynamic>(options);
      handler.resolve(response);
    } on DioException catch (e) {
      handler.next(e);
    }
  }
}
