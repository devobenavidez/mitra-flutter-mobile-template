import 'package:{{project_name.snakeCase()}}/features/items/domain/entities/item.dart';
import 'package:{{project_name.snakeCase()}}/features/items/domain/repositories/item_repository.dart';

/// Caso de uso: listar Items (espeja la query `GetItems` del backend).
class GetItems {
  const GetItems(this._repository);

  final ItemRepository _repository;

  Future<List<Item>> call() => _repository.getItems();
}
