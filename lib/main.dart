import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'app.dart';
import 'common/settings/settings_storage.dart';

Future<void> main() async {
  // Хранилище — плагин. До runApp Flutter ещё не готов говорить с
  // платформой, эта строка его готовит.
  WidgetsFlutterBinding.ensureInitialized();
  // push по умолчанию не меняет адрес; включаем отражение в URL.
  GoRouter.optionURLReflectsImperativeAPIs = true;
  // Настройки читаем до первого кадра. Иначе он нарисуется со светлой темой,
  // а через мгновение переключится на сохранённую тёмную.
  final settings = await SettingsStorage.create();
  runApp(PackagistCatalogApp(settings: settings));
}
