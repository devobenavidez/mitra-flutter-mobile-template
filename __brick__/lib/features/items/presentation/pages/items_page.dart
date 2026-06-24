import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:{{project_name.snakeCase()}}/core/i18n/gen/app_localizations.dart';
import 'package:{{project_name.snakeCase()}}/features/items/presentation/providers/items_providers.dart';
import 'package:{{project_name.snakeCase()}}/shared/failure_message.dart';

/// Lista de Items (golden-path). Estado async + pull-to-refresh + manejo de error.
class ItemsPage extends ConsumerWidget {
  const ItemsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final itemsAsync = ref.watch(itemsListProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.itemsTitle)),
      body: itemsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => _ErrorView(
          message: failureMessage(l10n, error),
          onRetry: () => ref.read(itemsListProvider.notifier).refresh(),
          retryLabel: l10n.retry,
        ),
        data: (items) => RefreshIndicator(
          onRefresh: () => ref.read(itemsListProvider.notifier).refresh(),
          child: ListView.builder(
            itemCount: items.length,
            itemBuilder: (context, i) {
              final item = items[i];
              return ListTile(
                title: Text(item.name),
                subtitle: Text(item.description),
                trailing: Icon(
                  item.isActive ? Icons.check_circle : Icons.cancel,
                  color: item.isActive ? Colors.green : Colors.grey,
                ),
                onTap: () => context.go('/items/${item.id}'),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({
    required this.message,
    required this.onRetry,
    required this.retryLabel,
  });

  final String message;
  final VoidCallback onRetry;
  final String retryLabel;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          ElevatedButton(onPressed: onRetry, child: Text(retryLabel)),
        ],
      ),
    );
  }
}
