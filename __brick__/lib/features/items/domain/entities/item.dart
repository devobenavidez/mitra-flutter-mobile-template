import 'package:freezed_annotation/freezed_annotation.dart';

part 'item.freezed.dart';

/// Entidad de dominio Item (espeja la entidad `Item` del backend).
/// Pura: no conoce DTOs, Dio, drift ni Flutter.
@freezed
abstract class Item with _$Item {
  const factory Item({
    required String id, // UUID v7
    required String name,
    required String description,
    required bool isActive,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _Item;
}
