import 'package:dio/dio.dart';
import 'package:{{project_name.snakeCase()}}/api/items.models.swagger.dart';
import 'package:{{project_name.snakeCase()}}/core/network/error_mapper.dart';

/// Fuente remota: habla con el backend vía Dio y devuelve DTOs generados.
/// Traduce cualquier [DioException] a [Failure] (core/error) antes de propagar.
class ItemsRemoteDataSource {
  ItemsRemoteDataSource(this._dio);

  final Dio _dio;

  Future<List<ItemDto>> fetchItems() async {
    try {
      final res = await _dio.get<List<dynamic>>('/items');
      return (res.data ?? [])
          .map((e) => ItemDto.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw mapDioException(e);
    }
  }

  Future<ItemDto> fetchItemById(String id) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>('/items/$id');
      return ItemDto.fromJson(res.data!);
    } on DioException catch (e) {
      throw mapDioException(e);
    }
  }
}
