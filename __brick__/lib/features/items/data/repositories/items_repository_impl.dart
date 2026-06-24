import 'package:{{project_name.snakeCase()}}/core/error/failure.dart';
import 'package:{{project_name.snakeCase()}}/features/items/data/datasources/items_local_data_source.dart';
import 'package:{{project_name.snakeCase()}}/features/items/data/datasources/items_remote_data_source.dart';
import 'package:{{project_name.snakeCase()}}/features/items/data/models/item_mapper.dart';
import 'package:{{project_name.snakeCase()}}/features/items/domain/entities/item.dart';
import 'package:{{project_name.snakeCase()}}/features/items/domain/repositories/item_repository.dart';

/// Combina remoto + cache. Estrategia offline-first: intenta la red, cachea el
/// resultado y, si la red falla ([NetworkFailure]), cae a la cache local.
class ItemsRepositoryImpl implements ItemRepository {
  ItemsRepositoryImpl({
    required ItemsRemoteDataSource remote,
    required ItemsLocalDataSource local,
  })  : _remote = remote,
        _local = local;

  final ItemsRemoteDataSource _remote;
  final ItemsLocalDataSource _local;

  @override
  Future<List<Item>> getItems() async {
    try {
      final items = (await _remote.fetchItems()).map((d) => d.toDomain()).toList();
      await _local.upsertItems(items);
      return items;
    } on NetworkFailure {
      final cached = await _local.cachedItems();
      if (cached.isNotEmpty) return cached;
      rethrow;
    }
  }

  @override
  Future<Item> getItemById(String id) async {
    try {
      final item = (await _remote.fetchItemById(id)).toDomain();
      await _local.upsertItems([item]);
      return item;
    } on NetworkFailure {
      final cached = await _local.cachedItemById(id);
      if (cached != null) return cached;
      rethrow;
    }
  }
}
