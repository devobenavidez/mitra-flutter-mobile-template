import 'package:{{project_name.snakeCase()}}/core/storage/app_database.dart';
import 'package:{{project_name.snakeCase()}}/features/items/data/models/item_mapper.dart';
import 'package:{{project_name.snakeCase()}}/features/items/domain/entities/item.dart';

/// Cache local (drift). Permite mostrar Items sin red (offline-first).
class ItemsLocalDataSource {
  ItemsLocalDataSource(this._db);

  final AppDatabase _db;

  Future<List<Item>> cachedItems() async {
    final rows = await _db.select(_db.itemRows).get();
    return rows.map((r) => r.toDomain()).toList();
  }

  Future<Item?> cachedItemById(String id) async {
    final row = await (_db.select(_db.itemRows)
          ..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    return row?.toDomain();
  }

  Future<void> upsertItems(List<Item> items) async {
    final now = DateTime.now().toUtc();
    await _db.batch((b) {
      b.insertAllOnConflictUpdate(
        _db.itemRows,
        items.map((i) => i.toCompanion(now)).toList(),
      );
    });
  }
}
