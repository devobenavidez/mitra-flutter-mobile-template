import 'package:{{project_name.snakeCase()}}/core/error/problem_details.dart';

/// Jerarquía de errores de dominio (espeja la jerarquía de excepciones del backend).
/// La UI mapea cada variante a un mensaje localizado; nunca muestra excepciones crudas.
sealed class Failure implements Exception {
  const Failure(this.message, {this.problem});

  /// Mensaje técnico (para logs); la UI usa claves ARB, no este texto.
  final String message;

  /// Problem Details RFC 7807 original, si el backend lo proveyó.
  final ProblemDetails? problem;

  @override
  String toString() => '$runtimeType: $message';
}

/// Sin conexión / timeout / DNS.
class NetworkFailure extends Failure {
  const NetworkFailure(super.message, {super.problem});
}

/// 400/422 — validación o request inválido. `problem.errors` trae el detalle por campo.
class ValidationFailure extends Failure {
  const ValidationFailure(super.message, {super.problem});
}

/// 401/403 — sesión expirada o sin permisos.
class AuthFailure extends Failure {
  const AuthFailure(super.message, {super.problem});
}

/// 5xx — error del servidor.
class ServerFailure extends Failure {
  const ServerFailure(super.message, {super.problem});
}

/// Cualquier otro caso no clasificado.
class UnknownFailure extends Failure {
  const UnknownFailure(super.message, {super.problem});
}
