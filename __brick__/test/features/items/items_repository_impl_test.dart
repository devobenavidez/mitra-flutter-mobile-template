import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:{{project_name.snakeCase()}}/api/items.models.swagger.dart';
import 'package:{{project_name.snakeCase()}}/core/error/failure.dart';
import 'package:{{project_name.snakeCase()}}/features/items/data/datasources/items_local_data_source.dart';
import 'package:{{project_name.snakeCase()}}/features/items/data/datasources/items_remote_data_source.dart';
import 'package:{{project_name.snakeCase()}}/features/items/data/repositories/items_repository_impl.dart';
import 'package:{{project_name.snakeCase()}}/features/items/domain/entities/item.dart';

class _MockRemote extends Mock implements ItemsRemoteDataSource {}

class _MockLocal extends Mock implements ItemsLocalDataSource {}

void main() {
  final ts = DateTime.utc(2026);
  final dto = ItemDto(
    id: '0190-7',
    name: 'A',
    description: 'desc',
    isActive: true,
    createdAt: ts,
    updatedAt: ts,
  );
  final item = Item(
    id: '0190-7',
    name: 'A',
    description: 'desc',
    isActive: true,
    createdAt: ts,
    updatedAt: ts,
  );

  setUpAll(() => registerFallbackValue(<Item>[]));

  late _MockRemote remote;
  late _MockLocal local;
  late ItemsRepositoryImpl repo;

  setUp(() {
    remote = _MockRemote();
    local = _MockLocal();
    repo = ItemsRepositoryImpl(remote: remote, local: local);
  });

  test('getItems mapea el DTO remoto y cachea el resultado', () async {
    when(remote.fetchItems).thenAnswer((_) async => [dto]);
    when(() => local.upsertItems(any())).thenAnswer((_) async {});

    final result = await repo.getItems();

    expect(result.single.id, item.id);
    verify(() => local.upsertItems(any())).called(1);
  });

  test('getItems cae a la cache ante NetworkFailure', () async {
    when(remote.fetchItems).thenThrow(const NetworkFailure('offline'));
    when(local.cachedItems).thenAnswer((_) async => [item]);

    final result = await repo.getItems();

    expect(result.single.id, item.id);
  });
}
