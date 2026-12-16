# PackagistCatalog — Flutter

Каталог PHP-пакетов Packagist на Flutter (Flutter 3.47, Dart 3.13).
Домен, источник данных и макет взяты из ЛР1 (КМП-версия каталога).
В ЛР3 моки заменены данными из сети: поиск и метаданные ходят в API
Packagist. В ЛР6 приложение помнит настройки и избранное, показывает
сохранённые данные без сети, перестраивает раскладку под ширину окна и
экспортирует избранное файлом.

## Запуск

```bash
flutter pub get

# web: порт фиксирован, иначе у нового адреса своё пустое хранилище
flutter run -d chrome --web-port 8080

# второй таргет — Android (наш эмулятор Pixel_9a; id смотрите flutter devices)
flutter run -d emulator-5554
```

`--web-port` обязателен: без него порт при каждом запуске новый, а у нового
адреса своё пустое хранилище.

Оба адреса API (`packagist.org/search.json` и
`packagist.org/packages/{name}.json`) отдают CORS-заголовок, поэтому
приложение работает в обычном браузере. Флаг `--disable-web-security`
не нужен.

Перед коммитами:

```bash
flutter analyze           # статический анализ
dart run tool/check_arb.dart   # проверка, что ARB ru/en согласованы
```

## Возможности

- Каталог загружается из сети (`packagist.org/search.json`, страница —
  15 пакетов, счётчик «Найдено пакетов» — поле `total` из ответа).
- Деталь пакета грузится своим запросом
  (`packagist.org/packages/{name}.json`) со своим индикатором: в ответе
  есть версии с `require` и счётчики (загрузки, звёзды). Наличие
  зависимостей из `require` проверяется параллельно (`Future.wait`).
- Пагинация: докрутил список — подгружается следующая страница без
  повторов; при обрыве догрузки внизу остаётся кнопка «Повторить».
- Без сети или при неверном адресе — сообщение по типу ошибки
  и кнопка «Повторить»: включил сеть, нажал — список появился.
- Поиск по имени и описанию, экран «ничего не найдено».
- Позиция списка, запрос и результат не теряются при возврате с детали.
- Переключение темы (светлая/тёмная/системная) и языка (ru/en)
  в шапке каталога; выбор сохраняется между запусками и читается до
  первого кадра.
- Без сети показывается сохранённый каталог с плашкой «показаны
  сохранённые данные»; открытая деталь тоже берётся из сохранённого.
- Избранное: звезда на детали, раздел «Избранное», хранится целиком
  и открывается без сети; кнопка экспорта отдаёт файл.
- Широкое окно (≥ 840): список слева, деталь справа; узкое — одна
  колонка, деталь открывается поверх с кнопкой «назад».

## Структура

```
lib/
  main.dart, app.dart        корень: настройки до runApp, сборка цепочки
                             данных и провайдеров
  common/
    settings/settings_storage.dart   SettingsStorage: тема и язык
    layout/                          Breakpoints (840) и AdaptiveShell
    platform/                        ExportResult и экспорт файла
                                     (условный импорт: web / io)
    network/
      dio_client.dart                Dio: адрес API, таймауты, лог в debug
      load_exception.dart            sealed LoadException и его подтипы
    navigation/app_router.dart       go_router: ShellRoute, /, /favorites,
                                     /package/:vendor/:project
    theme/                           AppColors, AppTheme, ThemeCubit
    localization/                    LocaleCubit
    widgets/                         LoadErrorView, экран для неизвестных адресов
  l10n/                        ARB ru/en + сгенерированная локализация
  features/package/
    data/
      api/package_api.dart           HTTP-клиент: один метод на один адрес
      dto/                           DTO ответов API и StoredPackageDto
                                     (формат хранилища, toJson/fromJson)
      data_sources/                  сетевой и локальный датасорсы
      mappers/                       DTO ↔ домен (и в обе стороны для хранилища)
      package_repository.dart        сеть или хранилище, флаг fromCache
      favorites_repository.dart      избранное и его экспорт
    domain/                          PhpPackage, PackagePage,
                                     IPackageRepository, IFavoritesRepository
    presentation/
      bloc/                          PackageListCubit, PackageDetailBloc,
                                     FavoritesCubit, состояния, события
      utils/                         compactCount
      view/                          экраны каталога, детали, избранного,
                                     виджеты (карточки, плашка, звезда)
```

Цепочка данных: **Dio → PackageApi → NetworkPackageDataSource →
PackageRepository → Cubit/Bloc → экран**, рядом с сетевым датасорсом —
локальный. Слои выше датасорсов не знают про dio, DTO и shared_preferences:
датасорс переводит `DioException` в свои `LoadException`, репозиторий
переводит DTO в домен через маппер, экраны видят только состояния и
`LoadException`.

## Ключевые решения

- **State manager — flutter_bloc.** Каталог на `PackageListCubit`
  (публичные методы `load()`, `search(query)`, `loadMore()`, `retry()`,
  Cubit живёт в корне приложения), деталь — на `PackageDetailBloc` с
  событием `PackageDetailOpened` (Bloc создаётся и закрывается вместе со
  своим экраном). Избранное — `FavoritesCubit` в корне. Состояния —
  sealed-классы, экран разбирает их через `switch`.
- **Гонки.** Сеть непредсказуема по времени: у Cubit есть счётчик
  запросов, ответ на устаревший запрос отбрасывается. У Bloc детали
  после каждого `await` стоит проверка `isClosed`, чтобы быстрый
  «назад» не приводил к ошибкам в консоли.
- **Пагинация — без библиотек.** `ListView` с футером: докрутил до
  конца — `loadMore()` грузит следующую страницу; повторные вызовы
  Cubit игнорирует. Обрыв догрузки — не ошибка экрана: список остаётся,
  внизу «Повторить» грузит ту же страницу, чтобы не пропустить записи.
- **DTO — json_serializable.** `fromJson` генерируется
  (`dart run build_runner build`), `.g.dart` в git. Ответ детали может
  быть minified: в старых версиях опущены поля, совпадающие с более
  новой версией, — маппер разворачивает наследование и выбирает
  последнюю стабильную версию (первая в списке может быть `BETA`).
- **Счётчики пакета.** Деталь берётся из `packages/{name}.json`: там есть
  и версии, и загрузки, и звёзды, поэтому второго запроса не нужно.
  В модели хранится число (`int`), компактную запись (`1.3B`) делает
  `presentation/utils/count_format.dart`.
- **Настройки.** `SettingsStorage` — обёртка над
  `SharedPreferencesWithCache`, ключи — константы внутри неё. Читается в
  `main` до `runApp` (после `WidgetsFlutterBinding.ensureInitialized()`),
  поэтому тема и язык верные с первого кадра. `ThemeCubit` и `LocaleCubit`
  получают его в конструкторе и пишут при каждом переключении.
- **Локальный датасорс.** `LocalPackageDataSource` на
  `SharedPreferencesAsync`: каждая страница каталога сохраняется сразу
  под своим ключом одной JSON-строкой, избранное и детали — под своими
  ключами. Старый/битый формат разбирается в `try`: не разобралось —
  считаем, что сохранённого нет.
- **Кэш вместо сети.** `PackageRepository` при
  `LoadNetworkException`/`LoadTimeoutException` читает сохранённое и
  возвращает `PackagePage(fromCache: true)`; ошибки сервера и 404
  показываются как есть. Если сохранённого нет — ошибка уходит наверх,
  экран показывает «Повторить». Деталь так же берётся из сохранённого.
- **Избранное.** `FavoritesRepository` над тем же локальным датасорсом:
  запись хранится целиком (`StoredPackageDto`) и маппится в обе стороны.
  `FavoritesCubit` живёт в корне; звезда на детали и экран избранного
  смотрят в одно состояние.
- **Адаптив — по ширине окна.** `Breakpoints.isExpanded` проверяет
  `MediaQuery.sizeOf(context).width >= 840`. `ShellRoute` в go_router
  оборачивает маршруты в `AdaptiveShell`: в широком окне список слева,
  экран маршрута справа, в узком — только экран маршрута. Деталь и
  избранное — вложенные маршруты внутри `/` (стрелка «назад» и список
  под деталью). Детали передаётся `key: ValueKey(name)`, чтобы при смене
  записи в широком окне Bloc пересоздавался.
- **Экспорт.** `ExportResult` — sealed-класс (`SavedTo`, `Downloaded`,
  `NotSupported`, `ExportFailed`). Реализация выбирается условным
  импортом: `file_export_web.dart` (`package:web`, Blob + скачивание),
  `file_export_io.dart` (`dart:io`, `path_provider`, путь на диске).
  Результат всегда показывается пользователю SnackBar'ом. Формат файла —
  JSON.
- **Подписи** — в ARB на двух языках, `tool/check_arb.dart` проверяет,
  что ключи и плейсхолдеры совпадают в обоих файлах.
- **Цвета и тема** — только из `AppColors` и `ColorScheme`; прямые
  `Colors.white` и русские строки в виджетах не используются.
