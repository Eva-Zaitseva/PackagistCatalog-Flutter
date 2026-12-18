import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../l10n/generated/app_localizations.dart';
import '../../../domain/php_package.dart';
import '../../bloc/favorites_cubit.dart';

/// Звезда в шапке детали: добавить запись в избранное или убрать.
class FavoriteButton extends StatelessWidget {
  const FavoriteButton({super.key, required this.package});

  final PhpPackage package;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // watch: кнопка перерисуется, когда изменится избранное.
    final selected = context.watch<FavoritesCubit>().contains(package.name);
    return IconButton(
      onPressed: () => context.read<FavoritesCubit>().toggle(package),
      tooltip: selected ? l10n.action_remove_favorite : l10n.action_add_favorite,
      icon: Icon(selected ? Icons.star : Icons.star_border),
    );
  }
}
