import 'package:{{project_name.snakeCase()}}/features/items/domain/entities/item.dart';
import 'package:{{project_name.snakeCase()}}/features/items/domain/repositories/item_repository.dart';

/// Caso de uso: obtener un Item por Id (espeja la query `GetItemById` del backend).
class GetItemById {
  const GetItemById(this._repository);

  final ItemRepository _repository;

  Future<Item> call(String id) => _repository.getItemById(id);
}
