import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../common/platform/export_result.dart';
import '../../domain/i_favorites_repository.dart';
import '../../domain/php_package.dart';

/// Избранное. Состояние — сами записи, целиком: экран избранного рисует их
/// без сети.
///
/// Cubit создаётся в корне: звезда на детали и экран избранного смотрят в
/// одно и то же состояние.
class FavoritesCubit extends Cubit<List<PhpPackage>> {
  FavoritesCubit(this._repository) : super(const []);

  final IFavoritesRepository _repository;

  /// Читает избранное с диска. Вызывается при запуске приложения.
  Future<void> load() async {
    final items = await _repository.getAll();
    if (!isClosed) emit(items);
  }

  bool contains(String name) => state.any((item) => item.name == name);

  /// Звезда на детали: добавить или убрать запись.
  Future<void> toggle(PhpPackage package) async {
    final next = contains(package.name)
        ? [
            for (final item in state)
              if (item.name != package.name) item,
          ]
        : [...state, package];
    // Экран обновляем сразу, запись на диск идёт следом.
    emit(next);
    await _repository.saveAll(next);
  }

  /// Кнопка «Экспортировать». Результат одноразовый, его показывает
  /// SnackBar, поэтому он возвращается экрану, а не кладётся в состояние.
  Future<ExportResult> export() => _repository.export(state);
}
