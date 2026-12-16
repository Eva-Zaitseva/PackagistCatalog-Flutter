import 'package:flutter/material.dart';

import '../../../../common/layout/breakpoints.dart';
import '../../../../l10n/generated/app_localizations.dart';
import 'package_list_screen.dart';

/// Экран по адресу «/».
///
/// В узком окне это список. В широком список уже стоит слева в каркасе, а
/// справа, пока запись не выбрана, подсказка.
class PackageHomeScreen extends StatelessWidget {
  const PackageHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Breakpoints.isExpanded(context)) return const PackageListScreen();
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      body: Center(
        child: Text(
          l10n.select_package_hint,
          style: theme.textTheme.titleMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
