import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../features/package/presentation/view/favorites_screen.dart';
import '../../features/package/presentation/view/package_detail_screen.dart';
import '../../features/package/presentation/view/package_home_screen.dart';
import '../layout/adaptive_shell.dart';
import '../widgets/page_not_found_screen.dart';

/// Экранные переходы: в широком окне список слева, экран маршрута справа.
/// В узком окне каркас показывает только сам экран, как раньше.
///
/// Деталь и избранное — вложенные маршруты внутри `/`: если открыть
/// `/package/...` по ссылке, под деталью остаётся список и стрелка «назад».
/// Избранное тоже внутри каркаса: в широком окне оно справа от списка.
final appRouter = GoRouter(
  initialLocation: '/',
  errorBuilder: (context, state) => const PageNotFoundScreen(),
  routes: [
    ShellRoute(
      builder: (context, state, child) => AdaptiveShell(child: child),
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const PackageHomeScreen(),
          routes: [
            GoRoute(
              path: 'favorites',
              builder: (context, state) => const FavoritesScreen(),
            ),
            GoRoute(
              // Имя пакета содержит '/', поэтому в пути оно в виде
              // %2F: /package/laravel%2Fframework
              path: 'package/:name',
              builder: (context, state) {
                final name = state.pathParameters['name']!;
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
