import 'package:drift/drift.dart';
import 'package:{{project_name.snakeCase()}}/api/items.models.swagger.dart';
import 'package:{{project_name.snakeCase()}}/core/storage/app_database.dart';
import 'package:{{project_name.snakeCase()}}/features/items/domain/entities/item.dart';

/// DTO generado (lib/api) → entidad de dominio.
extension ItemDtoMapper on ItemDto {
  Item toDomain() => Item(
        id: id,
        name: name,
        description: description,
        isActive: isActive,
        createdAt: createdAt,
        updatedAt: updatedAt,
      );
}

/// Fila de cache (drift) → entidad de dominio.
extension ItemRowMapper on ItemRow {
  Item toDomain() => Item(
        id: id,
        name: name,
        description: description,
        isActive: isActive,
        createdAt: createdAt,
        updatedAt: updatedAt,
      );
}

/// Entidad de dominio → companion para insertar/actualizar en la cache drift.
extension ItemToRow on Item {
  ItemRowsCompanion toCompanion(DateTime cachedAt) => ItemRowsCompanion(
        id: Value(id),
        name: Value(name),
        description: Value(description),
        isActive: Value(isActive),
        createdAt: Value(createdAt),
        updatedAt: Value(updatedAt),
        cachedAt: Value(cachedAt),
      );
}
