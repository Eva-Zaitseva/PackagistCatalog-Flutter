import 'package:flutter/material.dart';

import '../../features/package/presentation/view/package_list_screen.dart';
import 'breakpoints.dart';

/// Каркас вокруг списка и детали.
///
/// Узкое окно: показывает только текущий экран, список и деталь сменяют друг
/// друга, как раньше. Широкое окно: список всегда слева, справа текущий экран
/// маршрута, то есть деталь, избранное или подсказка «выберите пакет».
///
/// Список в широком окне живёт здесь, а не в маршруте, поэтому при смене
/// записи он не пересоздаётся и прокрутка остаётся на месте.
class AdaptiveShell extends StatelessWidget {
  const AdaptiveShell({super.key, required this.child});

  /// Экран текущего маршрута внутри каркаса.
  final Widget child;

  static const double _listWidth = 420;

  @override
  Widget build(BuildContext context) {
    if (!Breakpoints.isExpanded(context)) return child;
    return Row(
      children: [
        const SizedBox(width: _listWidth, child: PackageListScreen()),
        const VerticalDivider(width: 1),
        Expanded(child: child),
      ],
    );
  }
}
