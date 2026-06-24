import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:{{project_name.snakeCase()}}/core/i18n/gen/app_localizations.dart';
import 'package:{{project_name.snakeCase()}}/features/items/presentation/providers/items_providers.dart';
import 'package:{{project_name.snakeCase()}}/shared/failure_message.dart';

/// Detalle de un Item por Id.
class ItemDetailPage extends ConsumerWidget {
  const ItemDetailPage({required this.id, super.key});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final itemAsync = ref.watch(itemDetailProvider(id));

    return Scaffold(
      appBar: AppBar(title: Text(l10n.itemsTitle)),
      body: itemAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text(failureMessage(l10n, error))),
        data: (item) => Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(item.name, style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 8),
              Text(item.description),
              const SizedBox(height: 16),
              Text('ID: ${item.id}'),
              Text('Activo: ${item.isActive}'),
              Text('Creado: ${item.createdAt.toIso8601String()}'),
            ],
          ),
        ),
      ),
    );
  }
}
