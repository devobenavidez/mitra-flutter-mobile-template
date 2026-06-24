import 'package:dio/dio.dart';
import 'package:{{project_name.snakeCase()}}/core/network/auth_interceptor.dart';
import 'package:{{project_name.snakeCase()}}/core/storage/secure_token_store.dart';

/// Construye el Dio de la app: base URL del flavor + interceptores
/// (auth/refresh y logging en debug). El mapeo de errores a [Failure] lo hacen
/// los datasources al capturar [DioException] (ver core/network/error_mapper).
Dio buildAppDio({
  required String baseUrl,
  required SecureTokenStore tokenStore,
  required Future<bool> Function() onRefresh,
}) {
  final dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 20),
      contentType: 'application/json',
    ),
  );

  dio.interceptors.add(
    AuthInterceptor(tokenStore: tokenStore, dio: dio, onRefresh: onRefresh),
  );

  assert(() {
    dio.interceptors.add(
      LogInterceptor(requestBody: true, responseBody: true),
    );
    return true;
  }(), 'LogInterceptor solo se agrega en builds de debug');

  return dio;
}
