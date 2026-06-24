import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:{{project_name.snakeCase()}}/core/di/providers.dart';
import 'package:{{project_name.snakeCase()}}/features/items/data/datasources/items_local_data_source.dart';
import 'package:{{project_name.snakeCase()}}/features/items/data/datasources/items_remote_data_source.dart';
import 'package:{{project_name.snakeCase()}}/features/items/data/repositories/items_repository_impl.dart';
import 'package:{{project_name.snakeCase()}}/features/items/domain/entities/item.dart';
import 'package:{{project_name.snakeCase()}}/features/items/domain/repositories/item_repository.dart';

final itemsRemoteDataSourceProvider = Provider<ItemsRemoteDataSource>(
  (ref) => ItemsRemoteDataSource(ref.watch(dioProvider)),
);

final itemsLocalDataSourceProvider = Provider<ItemsLocalDataSource>(
  (ref) => ItemsLocalDataSource(ref.watch(appDatabaseProvider)),
);

/// Punto de inyección del repositorio (se sobreescribe en tests).
final itemRepositoryProvider = Provider<ItemRepository>(
  (ref) => ItemsRepositoryImpl(
    remote: ref.watch(itemsRemoteDataSourceProvider),
    local: ref.watch(itemsLocalDataSourceProvider),
  ),
);

/// Estado de la lista de Items (offline-first vía el repositorio).
class ItemsListNotifier extends AsyncNotifier<List<Item>> {
  @override
  Future<List<Item>> build() => ref.watch(itemRepositoryProvider).getItems();

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => ref.read(itemRepositoryProvider).getItems(),
    );
  }
}

final itemsListProvider =
    AsyncNotifierProvider<ItemsListNotifier, List<Item>>(ItemsListNotifier.new);

/// Detalle de un Item por Id.
final itemDetailProvider = FutureProvider.autoDispose.family<Item, String>(
  (ref, id) => ref.watch(itemRepositoryProvider).getItemById(id),
);
