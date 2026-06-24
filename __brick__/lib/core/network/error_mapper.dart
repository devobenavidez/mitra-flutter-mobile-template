import 'package:dio/dio.dart';
import 'package:{{project_name.snakeCase()}}/core/error/failure.dart';
import 'package:{{project_name.snakeCase()}}/core/error/problem_details.dart';

/// Traduce una [DioException] a la jerarquía [Failure], leyendo el cuerpo
/// RFC 7807 del backend cuando está presente.
Failure mapDioException(DioException e) {
  switch (e.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.connectionError:
      return NetworkFailure(e.message ?? 'Network error');
    case DioExceptionType.badResponse:
      return _mapResponse(e);
    case DioExceptionType.cancel:
    case DioExceptionType.badCertificate:
    case DioExceptionType.unknown:
      return UnknownFailure(e.message ?? 'Unknown error');
  }
}

Failure _mapResponse(DioException e) {
  final status = e.response?.statusCode ?? 0;
  final data = e.response?.data;
  final problem = data is Map<String, dynamic>
      ? ProblemDetails.fromJson(data)
      : null;
  final msg = problem?.detail ?? problem?.title ?? 'HTTP $status';

  return switch (status) {
    400 || 422 => ValidationFailure(msg, problem: problem),
    401 || 403 => AuthFailure(msg, problem: problem),
    >= 500 => ServerFailure(msg, problem: problem),
    _ => UnknownFailure(msg, problem: problem),
  };
}
