import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:{{project_name.snakeCase()}}/core/auth/auth_controller.dart';
import 'package:{{project_name.snakeCase()}}/core/auth/auth_state.dart';
import 'package:{{project_name.snakeCase()}}/features/items/presentation/pages/item_detail_page.dart';
import 'package:{{project_name.snakeCase()}}/features/items/presentation/pages/items_page.dart';
import 'package:{{project_name.snakeCase()}}/shared/pages/login_page.dart';
import 'package:{{project_name.snakeCase()}}/shared/pages/splash_page.dart';

/// go_router con guard de auth. Se reconstruye (refresh) cuando cambia el
/// estado de sesión, vía un [Listenable] alimentado por Riverpod.
final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<AuthState>(const AuthUnknown());
  ref
    ..onDispose(refresh.dispose)
    ..listen(authControllerProvider, (_, next) => refresh.value = next);

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: refresh,
    redirect: (context, state) {
      final auth = ref.read(authControllerProvider);
      final loc = state.matchedLocation;

      return switch (auth) {
        AuthUnknown() => loc == '/splash' ? null : '/splash',
        Unauthenticated() => loc == '/login' ? null : '/login',
        Authenticated() =>
          (loc == '/login' || loc == '/splash') ? '/items' : null,
      };
    },
    routes: [
      GoRoute(path: '/splash', builder: (_, _) => const SplashPage()),
      GoRoute(path: '/login', builder: (_, _) => const LoginPage()),
      GoRoute(path: '/items', builder: (_, _) => const ItemsPage()),
      GoRoute(
        path: '/items/:id',
        builder: (_, state) =>
            ItemDetailPage(id: state.pathParameters['id']!),
      ),
    ],
  );
});
