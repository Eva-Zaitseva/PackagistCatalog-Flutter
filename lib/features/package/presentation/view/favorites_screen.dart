import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../common/navigation/app_router.dart';
import '../../../../common/platform/export_result.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/php_package.dart';
import '../bloc/favorites_cubit.dart';
import 'widgets/package_card.dart';

/// Экран избранного. Записи берутся из хранилища, сеть не нужна.
class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.favorites_title),
        actions: [
          BlocBuilder<FavoritesCubit, List<PhpPackage>>(
            builder: (context, items) => IconButton(
              // Экспортировать пустой список незачем.
              onPressed: items.isEmpty ? null : () => _export(context),
              tooltip: l10n.action_export_favorites,
              icon: const Icon(Icons.file_download_outlined),
            ),
          ),
        ],
      ),
      body: BlocBuilder<FavoritesCubit, List<PhpPackage>>(
        builder: (context, items) => items.isEmpty
            ? Center(child: Text(l10n.favorites_empty))
            : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: items.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final package = items[index];
                  return PackageCard(
                    package: package,
                    // push: в узком окне деталь открывается поверх избранного,
                    // «назад» возвращает в избранное, а не в каталог.
                    onTap: () =>
                        context.push(AppRoutes.detail(package.name)),
                  );
                },
              ),
      ),
    );
  }

  /// Результат показываем всегда, и неудачный тоже: молчать нельзя.
  Future<void> _export(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final cubit = context.read<FavoritesCubit>();
    final result = await cubit.export();
    final message = switch (result) {
      SavedTo(:final path) => l10n.export_saved_to(path),
      Downloaded() => l10n.export_downloaded,
      NotSupported() => l10n.export_not_supported,
      ExportFailed(:final reason) => l10n.export_failed(reason),
    };
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }
}
