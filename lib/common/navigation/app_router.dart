import 'package:go_router/go_router.dart';

import '../../features/package/presentation/view/package_detail_screen.dart';
import '../../features/package/presentation/view/package_list_screen.dart';
import '../widgets/page_not_found_screen.dart';

/// Экраны переходят через `context.push`; включаем отражение
/// императивных переходов в URL, чтобы адресная строка всегда
/// показывала настоящий путь (включается в main.dart).
/// Деталь вложена в список, чтобы при прямой ссылке под ней оставался
/// список и в шапке была стрелка «назад».
final appRouter = GoRouter(
  initialLocation: '/',
  errorBuilder: (context, state) => const PageNotFoundScreen(),
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const PackageListScreen(),
      routes: [
        GoRoute(
          // Имя пакета содержит '/', поэтому в пути оно в виде
          // %2F: /package/laravel%2Fframework
          path: 'package/:name',
          builder: (context, state) {
            final name = state.pathParameters['name']!;
            return PackageDetailScreen(name: name);
          },
        ),
      ],
    ),
  ],
);
