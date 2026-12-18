import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'common/localization/locale_cubit.dart';
import 'common/navigation/app_router.dart';
import 'common/network/dio_client.dart';
import 'common/settings/settings_storage.dart';
import 'common/theme/app_theme.dart';
import 'common/theme/theme_cubit.dart';
import 'features/package/data/api/package_api.dart';
import 'features/package/data/data_sources/local_package_data_source.dart';
import 'features/package/data/data_sources/network_package_data_source.dart';
import 'features/package/data/favorites_repository.dart';
import 'features/package/data/package_repository.dart';
import 'features/package/domain/i_favorites_repository.dart';
import 'features/package/domain/i_package_repository.dart';
import 'features/package/presentation/bloc/favorites_cubit.dart';
import 'features/package/presentation/bloc/package_list_cubit.dart';
import 'l10n/generated/app_localizations.dart';

/// Корень приложения: сборка цепочки данных и общие Cubit регистрируются
/// здесь, выше MaterialApp.
///
/// [settings] прочитаны в `main` до первого кадра: тема и язык не мигают.
class PackagistCatalogApp extends StatelessWidget {
  const PackagistCatalogApp({super.key, required this.settings});

  final SettingsStorage settings;

  @override
  Widget build(BuildContext context) {
    // Один локальный датасорс на всё приложение: его делят кэш каталога,
    // детали и избранное.
    final local = LocalPackageDataSource(SharedPreferencesAsync());
    return MultiRepositoryProvider(
      providers: [
        // Dio создаётся один раз и передаётся в API-клиент через
        // конструктор; дальше цепочка собирается наружу:
        // Dio → API → датасорс → репозиторий.
        RepositoryProvider<IPackageRepository>(
          create: (_) => PackageRepository(
            NetworkPackageDataSource(
              PackageApi(createDio()),
            ),
            local,
          ),
        ),
        RepositoryProvider<IFavoritesRepository>(
          create: (_) => FavoritesRepository(local),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          // Список в корне: запрос и результат не теряются при
          // переходе на деталь и обратно.
          BlocProvider<PackageListCubit>(
            create: (context) =>
                PackageListCubit(context.read<IPackageRepository>())..load(),
          ),
          // Избранное нужно и детали, и своему экрану, поэтому оно здесь.
          BlocProvider<FavoritesCubit>(
            create: (context) =>
                FavoritesCubit(context.read<IFavoritesRepository>())..load(),
          ),
          BlocProvider<ThemeCubit>(create: (_) => ThemeCubit(settings)),
          BlocProvider<LocaleCubit>(create: (_) => LocaleCubit(settings)),
        ],
        child: const _AppView(),
      ),
    );
  }
}

/// Отдельный виджет ниже провайдеров, чтобы читать их состояния
/// через `context.watch`.
class _AppView extends StatelessWidget {
  const _AppView();

  @override
  Widget build(BuildContext context) {
    final themeMode = context.watch<ThemeCubit>().state.mode;
    final locale = context.watch<LocaleCubit>().state.locale;

    return MaterialApp.router(
      title: 'PackagistCatalog',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: appRouter,
    );
  }
}
