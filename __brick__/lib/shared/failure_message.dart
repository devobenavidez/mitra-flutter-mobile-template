import 'package:{{project_name.snakeCase()}}/core/error/failure.dart';
import 'package:{{project_name.snakeCase()}}/core/i18n/gen/app_localizations.dart';

/// Traduce un error (idealmente un [Failure]) a un mensaje localizado para la UI.
String failureMessage(AppLocalizations l10n, Object error) {
  return switch (error) {
    NetworkFailure() => l10n.errorNetwork,
    AuthFailure() => l10n.errorAuth,
    ServerFailure() => l10n.errorServer,
    ValidationFailure(:final problem) => problem?.detail ?? l10n.errorUnknown,
    _ => l10n.errorUnknown,
  };
}
