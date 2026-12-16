import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../features/package/presentation/view/favorites_screen.dart';
import '../../features/package/presentation/view/package_detail_screen.dart';
import '../../features/package/presentation/view/package_home_screen.dart';
import '../layout/adaptive_shell.dart';
import '../widgets/page_not_found_screen.dart';

/// Адреса экранов. Строки путей собраны здесь, чтобы не расходиться по
/// проекту.
abstract final class AppRoutes {
  static const String list = '/';
  static const String favorites = '/favorites';

  /// Деталь пакета: имя `vendor/project` разбивается на два сегмента пути.
  ///
  /// Так слэш в имени — обычный разделитель адреса, и страница детали
  /// переживает перезагрузку браузера (F5), а не показывает «нет страницы».
  static String detail(String name) {
    final slash = name.indexOf('/');
    if (slash < 0) {
      return '/package/${Uri.encodeComponent(name)}';
    }
    final vendor = name.substring(0, slash);
    final project = name.substring(slash + 1);
    return '/package/${Uri.encodeComponent(vendor)}/'
        '${Uri.encodeComponent(project)}';
  }
}

/// Экранные переходы: в широком окне список слева, экран маршрута справа.
/// В узком окне каркас показывает только сам экран, как раньше.
///
/// Деталь и избранное — вложенные маршруты внутри `/`: если открыть
/// `/package/...` по ссылке, под деталью остаётся список и стрелка «назад».
/// Избранное тоже внутри каркаса: в широком окне оно справа от списка.
final appRouter = GoRouter(
  initialLocation: AppRoutes.list,
  errorBuilder: (context, state) => const PageNotFoundScreen(),
  routes: [
    ShellRoute(
      builder: (context, state, child) => AdaptiveShell(child: child),
      routes: [
        GoRoute(
          path: AppRoutes.list,
          builder: (context, state) => const PackageHomeScreen(),
          routes: [
            GoRoute(
              path: 'favorites',
              builder: (context, state) => const FavoritesScreen(),
            ),
            GoRoute(
              // Имя пакета — vendor/project: два сегмента пути.
              path: 'package/:vendor/:project',
              builder: (context, state) {
                final name =
                    '${state.pathParameters['vendor']!}/${state.pathParameters['project']!}';
                // Ключ по имени обязателен: в широком окне при смене записи
                // go_router переиспользует страницу, и без ключа Bloc детали
                // остался бы от прошлой записи.
                return PackageDetailScreen(key: ValueKey(name), name: name);
              },
            ),
          ],
        ),
      ],
    ),
  ],
);
