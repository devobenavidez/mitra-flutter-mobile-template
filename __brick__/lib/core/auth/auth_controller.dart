import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:{{project_name.snakeCase()}}/core/auth/auth_state.dart';
import 'package:{{project_name.snakeCase()}}/core/config/app_config.dart';
import 'package:{{project_name.snakeCase()}}/core/di/providers.dart';
import 'package:{{project_name.snakeCase()}}/core/storage/secure_token_store.dart';

/// Maneja la sesión: arranque, login (intercambio del id_token de Google por
/// el JWT del backend — mismo flujo que web), refresh y logout.
///
/// El sign-in de Google (obtención del id_token) es un *seam*: añade el paquete
/// `google_sign_in` y llama a [loginWithIdToken] con el token resultante.
class AuthController extends Notifier<AuthState> {
  late final SecureTokenStore _tokenStore = ref.read(secureTokenStoreProvider);
  late final AppConfig _config = ref.read(appConfigProvider);

  @override
  AuthState build() {
    // Resolución diferida: el router muestra splash mientras tanto.
    unawaited(Future.microtask(_restore));
    return const AuthUnknown();
  }

  Future<void> _restore() async {
    final token = await _tokenStore.readAccessToken();
    state = token != null ? const Authenticated() : const Unauthenticated();
  }

  /// Intercambia el id_token de Google por el par access/refresh del backend.
  Future<void> loginWithIdToken(String googleIdToken) async {
    final dio = _rawDio();
    final res = await dio.post<Map<String, dynamic>>(
      '/api/v1/auth/google',
      data: {'idToken': googleIdToken},
    );
    final body = res.data!;
    await _tokenStore.saveTokens(
      accessToken: body['accessToken'] as String,
      refreshToken: body['refreshToken'] as String,
    );
    state = const Authenticated();
  }

  /// Intenta refrescar el access token. Devuelve true si lo logró.
  /// Lo invoca el [AuthInterceptor] ante un 401. Usa un Dio "crudo" (sin el
  /// interceptor de auth) para no entrar en recursión.
  Future<bool> refresh() async {
    final refreshToken = await _tokenStore.readRefreshToken();
    if (refreshToken == null) {
      await logout();
      return false;
    }
    try {
      final res = await _rawDio().post<Map<String, dynamic>>(
        '/api/v1/auth/refresh',
        data: {'refreshToken': refreshToken},
      );
      final body = res.data!;
      await _tokenStore.saveTokens(
        accessToken: body['accessToken'] as String,
        refreshToken: body['refreshToken'] as String,
      );
      return true;
    } on DioException {
      await logout();
      return false;
    }
  }

  Future<void> logout() async {
    await _tokenStore.clear();
    state = const Unauthenticated();
  }

  Dio _rawDio() => Dio(BaseOptions(baseUrl: _config.apiBaseUrl));
}

final authControllerProvider =
    NotifierProvider<AuthController, AuthState>(AuthController.new);
