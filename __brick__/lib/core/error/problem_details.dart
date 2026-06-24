/// Modelo RFC 7807 (Problem Details) que emite el backend de la constelación.
/// Incluye los campos extra que produce su `ProblemDetailsFactory`
/// (`errorCode`, `domain`, `traceId`, `timestamp`) como opcionales.
class ProblemDetails {
  const ProblemDetails({
    this.type,
    this.title,
    this.status,
    this.detail,
    this.instance,
    this.errorCode,
    this.domain,
    this.traceId,
    this.timestamp,
    this.errors = const {},
  });

  factory ProblemDetails.fromJson(Map<String, dynamic> json) {
    return ProblemDetails(
      type: json['type'] as String?,
      title: json['title'] as String?,
      status: json['status'] as int?,
      detail: json['detail'] as String?,
      instance: json['instance'] as String?,
      errorCode: json['errorCode'] as String?,
      domain: json['domain'] as String?,
      traceId: json['traceId'] as String?,
      timestamp: json['timestamp'] as String?,
      errors: (json['errors'] as Map<String, dynamic>?)?.map(
            (k, v) => MapEntry(
              k,
              (v as List<dynamic>).map((e) => e.toString()).toList(),
            ),
          ) ??
          const {},
    );
  }

  final String? type;
  final String? title;
  final int? status;
  final String? detail;
  final String? instance;
  final String? errorCode;
  final String? domain;
  final String? traceId;
  final String? timestamp;

  /// Errores de validación por campo (presente en 400/422).
  final Map<String, List<String>> errors;
}
