import 'package:{{project_name.snakeCase()}}/features/items/domain/entities/item.dart';

/// Puerto del dominio. Las implementaciones lanzan [Failure] (core/error) ante
/// errores; la capa de presentación los captura con `AsyncValue.guard`.
abstract class ItemRepository {
  /// Lista los Items. Con cache: si la red falla, devuelve lo cacheado.
  Future<List<Item>> getItems();

  /// Obtiene un Item por su Id (UUID v7).
  Future<Item> getItemById(String id);
}
