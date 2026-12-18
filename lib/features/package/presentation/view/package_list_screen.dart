import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../common/localization/locale_cubit.dart';
import '../../../../common/navigation/app_router.dart';
import '../../../../common/theme/theme_cubit.dart';
import '../../../../common/widgets/load_error_view.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/php_package.dart';
import '../bloc/package_list_cubit.dart';
import '../bloc/package_list_state.dart';
import 'widgets/cache_banner.dart';
import 'widgets/package_card.dart';

/// Экран каталога PHP-пакетов.
///
/// Экран рисует состояние Cubit и вызывает его методы,
/// решений сам не принимает.
class PackageListScreen extends StatelessWidget {
  const PackageListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.catalog_title),
        actions: [
          IconButton(
            onPressed: () => context.push(AppRoutes.favorites),
            tooltip: l10n.action_open_favorites,
            icon: const Icon(Icons.star_outline),
          ),
          const _ThemeMenu(),
          const _LanguageMenu(),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Поле поиска живёт вне switch по состояниям: пока идёт
          // загрузка или пришла ошибка, поле не пересоздаётся
          // и фокус не теряется.
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: BlocBuilder<PackageListCubit, PackageListState>(
              builder: (context, state) {
                final query = switch (state) {
                  PackageListLoading(:final query) => query,
                  PackageListLoaded(:final query) => query,
                  PackageListNotFound(:final query) => query,
                  PackageListFailure(:final query) => query,
                };
                return _SearchField(query: query);
              },
            ),
          ),
          // Плашка видна, только когда список прочитан из хранилища.
          BlocSelector<PackageListCubit, PackageListState, bool>(
            selector: (state) => state is PackageListLoaded && state.fromCache,
            builder: (context, fromCache) =>
                fromCache ? const CacheBanner() : const SizedBox.shrink(),
          ),
          Expanded(
            child: BlocBuilder<PackageListCubit, PackageListState>(
              builder: (context, state) {
                return switch (state) {
                  PackageListLoading() =>
                    const Center(child: CircularProgressIndicator()),
                  PackageListLoaded() => _CatalogBody(
                      packages: state.packages,
                      total: state.total,
                      hasMore: state.hasMore,
                      isLoadingMore: state.isLoadingMore,
                      loadMoreFailed: state.loadMoreFailed,
                    ),
                  PackageListNotFound(:final query) => _NotFoundView(query: query),
                  PackageListFailure(:final query, :final exception) =>
                    LoadErrorView(
                      exception: exception,
                      // Повторяем тот же запрос, сразу показав индикатор.
                      onRetry: () =>
                          context.read<PackageListCubit>().retry(query),
                    ),
                };
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Список пакетов с пагинацией: к концу списка подгружается
/// следующая страница.
class _CatalogBody extends StatelessWidget {
  const _CatalogBody({
    required this.packages,
    required this.total,
    required this.hasMore,
    required this.isLoadingMore,
    required this.loadMoreFailed,
  });

  final List<PhpPackage> packages;
  final int total;
  final bool hasMore;
  final bool isLoadingMore;
  final bool loadMoreFailed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Text(
            l10n.package_count(total),
            style: Theme.of(context).textTheme.titleSmall,
          ),
        ),
        Expanded(
          child: _PackageListView(
            packages: packages,
            hasMore: hasMore,
            isLoadingMore: isLoadingMore,
            loadMoreFailed: loadMoreFailed,
          ),
        ),
      ],
    );
  }
}

/// Поле поиска. Контроллер создаётся один раз в initState,
/// иначе при каждой перерисовке курсор прыгал бы в начало.
class _SearchField extends StatefulWidget {
  const _SearchField({required this.query});

  final String query;

  @override
  State<_SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<_SearchField> {
  /// Пауза после последней буквы: уходит один запрос, а не на каждую.
  static const _debounceDelay = Duration(milliseconds: 400);

  late final TextEditingController _controller;
  Timer? _debounceTimer;

  /// Поиск с задержкой: пока пользователь печатает, запросы не летят.
  void _searchLater(String value) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(_debounceDelay, () {
      if (!mounted) return;
      context.read<PackageListCubit>().search(value);
    });
  }

  /// Поиск сразу: Enter или кнопка сброса.
  void _searchNow(String value) {
    _debounceTimer?.cancel();
    context.read<PackageListCubit>().search(value);
  }

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.query);
  }

  @override
  void didUpdateWidget(_SearchField oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Запрос пришёл из состояния Cubit (например, после сброса кнопкой);
    // своё содержимое поля не перетираем, чтобы не рвать ввод.
    if (widget.query != oldWidget.query && widget.query != _controller.text) {
      _controller.text = widget.query;
    }
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return TextField(
      controller: _controller,
      onChanged: (value) {
        setState(() {}); // прячет/показывает кнопку сброса
        _searchLater(value);
      },
      onSubmitted: _searchNow,
      decoration: InputDecoration(
        labelText: l10n.search_packages,
        hintText: l10n.search_hint,
        prefixIcon: const Icon(Icons.search),
        suffixIcon: _controller.text.isEmpty
            ? null
            : IconButton(
                icon: const Icon(Icons.clear),
                onPressed: () {
                  // Сбрасываем и поле, и запрос: иначе список очистится,
                  // а текст в поле останется.
                  _controller.clear();
                  _searchNow('');
                  setState(() {});
                },
              ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      maxLines: 1,
    );
  }
}

/// Список пакетов с пагинацией: к концу списка подгружается
/// следующая страница.
class _PackageListView extends StatelessWidget {
  const _PackageListView({
    required this.packages,
    required this.hasMore,
    required this.isLoadingMore,
    required this.loadMoreFailed,
  });

  final List<PhpPackage> packages;
  final bool hasMore;
  final bool isLoadingMore;
  final bool loadMoreFailed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    // Последний элемент — футер пагинации.
    final itemCount = packages.length + (hasMore ? 1 : 0);

    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        // Докрутил почти до конца — просим следующую страницу.
        // Повторные вызовы не страшны: Cubit игнорирует лишние.
        if (notification.metrics.pixels >=
            notification.metrics.maxScrollExtent - 200) {
          context.read<PackageListCubit>().loadMore();
        }
        return false;
      },
      child: ListView.separated(
        // PageStorageKey сохраняет позицию прокрутки, даже если
        // дерево списка пересоздаётся.
        key: const PageStorageKey('package-list'),
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
        itemCount: itemCount,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          if (index >= packages.length) {
            return _LoadMoreFooter(
              isLoadingMore: isLoadingMore,
              loadMoreFailed: loadMoreFailed,
              failedText: l10n.load_more_failed,
              retryText: l10n.retry,
            );
          }

          final package = packages[index];
          return PackageCard(
            package: package,
            // go, а не push: в широком окне новая запись заменяет
            // открытую справа, а не ложится поверх неё. В узком под
            // деталью всё равно окажется список: маршрут вложенный.
            onTap: () {
              context.go(AppRoutes.detail(package.name));
            },
          );
        },
      ),
    );
  }
}

/// Футер пагинации: индикатор догрузки или «Повторить» после обрыва.
class _LoadMoreFooter extends StatelessWidget {
  const _LoadMoreFooter({
    required this.isLoadingMore,
    required this.loadMoreFailed,
    required this.failedText,
    required this.retryText,
  });

  final bool isLoadingMore;
  final bool loadMoreFailed;
  final String failedText;
  final String retryText;

  @override
  Widget build(BuildContext context) {
    if (isLoadingMore) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(12),
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(strokeWidth: 3),
          ),
        ),
      );
    }

    if (loadMoreFailed) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            children: [
              Text(
                failedText,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
              const SizedBox(height: 4),
              // Грузится та же страница: сдвигать нумерацию нельзя,
              // иначе часть списка пропустится.
              TextButton.icon(
                onPressed: () => context.read<PackageListCubit>().loadMore(),
                icon: const Icon(Icons.refresh, size: 18),
                label: Text(retryText),
              ),
            ],
          ),
        ),
      );
    }

    // Есть ещё страницы, но догрузка ещё не началась.
    return const SizedBox(height: 8);
  }
}

/// Экран «ничего не найдено».
class _NotFoundView extends StatelessWidget {
  const _NotFoundView({required this.query});

  final String query;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.search_off,
              size: 64,
              color: colorScheme.outline,
            ),
            const SizedBox(height: 16),
            Text(
              l10n.nothing_found_title,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              l10n.nothing_found_subtitle(query),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Кнопка меню в шапке: выбор режима темы.
class _ThemeMenu extends StatelessWidget {
  const _ThemeMenu();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return PopupMenuButton<ThemeMode>(
      icon: const Icon(Icons.brightness_6_outlined),
      tooltip: l10n.theme_setting,
      onSelected: (mode) => context.read<ThemeCubit>().set(mode),
      itemBuilder: (context) => [
        PopupMenuItem(
          value: ThemeMode.system,
          child: Text(l10n.theme_system),
        ),
        PopupMenuItem(
          value: ThemeMode.light,
          child: Text(l10n.theme_light),
        ),
        PopupMenuItem(
          value: ThemeMode.dark,
          child: Text(l10n.theme_dark),
        ),
      ],
    );
  }
}

/// Кнопка меню в шапке: выбор языка подписей интерфейса.
class _LanguageMenu extends StatelessWidget {
  const _LanguageMenu();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return PopupMenuButton<String>(
      icon: const Icon(Icons.language),
      tooltip: l10n.language_setting,
      onSelected: (value) {
        final cubit = context.read<LocaleCubit>();
        switch (value) {
          case 'ru':
            cubit.setRussian();
          case 'en':
            cubit.setEnglish();
          default:
            cubit.setSystem();
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem(
          value: 'system',
          child: Text(l10n.language_system),
        ),
        PopupMenuItem(
          value: 'ru',
          child: Text(l10n.language_russian),
        ),
        PopupMenuItem(
          value: 'en',
          child: Text(l10n.language_english),
        ),
      ],
    );
  }
}
