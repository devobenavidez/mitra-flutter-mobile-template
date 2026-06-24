/// Estado de sesión observado por el router (guard) y la UI.
sealed class AuthState {
  const AuthState();
}

/// Aún no se resolvió si hay sesión (arranque de la app).
class AuthUnknown extends AuthState {
  const AuthUnknown();
}

class Authenticated extends AuthState {
  const Authenticated();
}

class Unauthenticated extends AuthState {
  const Unauthenticated();
}
