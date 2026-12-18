// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get catalog_title => 'PHP Packages Catalog';

  @override
  String get search_packages => 'Search packages';

  @override
  String get search_hint => 'For example, laravel';

  @override
  String package_count(int count) {
    return 'Packages found: $count';
  }

  @override
  String version(String version) {
    return 'Version: $version';
  }

  @override
  String downloads(String downloads) {
    return 'Downloads: $downloads';
  }

  @override
  String stars(int stars) {
    return 'Stars: $stars';
  }

  @override
  String get package_information => 'Package information';

  @override
  String get dependencies_title => 'Dependencies (require)';

  @override
  String get no_dependencies => 'This package has no listed dependencies.';

  @override
  String get open_package => 'Open package';

  @override
  String get package_not_found => 'Not found in the catalog';

  @override
  String get checking_dependency => 'Checking…';

  @override
  String get detail_not_found => 'Package not found in the catalog';

  @override
  String get page_not_found => 'There is no such page';

  @override
  String get retry => 'Retry';

  @override
  String get error_loading_title => 'Failed to load data';

  @override
  String get error_network =>
      'No network connection. Check your internet and try again.';

  @override
  String get error_timeout => 'The server did not respond in time. Try again.';

  @override
  String get error_client =>
      'The server rejected the request. Check the address and try again.';

  @override
  String get error_server =>
      'Packagist is temporarily unavailable. Try again later.';

  @override
  String get error_data => 'The server sent an unexpected response.';

  @override
  String get load_more_failed => 'Could not load the next page';

  @override
  String get nothing_found_title => 'Nothing found';

  @override
  String nothing_found_subtitle(String query) {
    return 'No packages match \"$query\". Try a different query.';
  }

  @override
  String get theme_setting => 'Theme';

  @override
  String get theme_system => 'System';

  @override
  String get theme_light => 'Light';

  @override
  String get theme_dark => 'Dark';

  @override
  String get language_setting => 'Language';

  @override
  String get language_system => 'System';

  @override
  String get language_russian => 'Russian';

  @override
  String get language_english => 'English';

  @override
  String get cache_banner => 'Showing saved data — no network';

  @override
  String get select_package_hint => 'Select a package on the left';

  @override
  String get favorites_title => 'Favorites';

  @override
  String get favorites_empty => 'No favorites yet';

  @override
  String get action_open_favorites => 'Favorites';

  @override
  String get action_add_favorite => 'Add to favorites';

  @override
  String get action_remove_favorite => 'Remove from favorites';

  @override
  String get action_export_favorites => 'Export favorites';

  @override
  String get export_downloaded => 'The file is being downloaded by the browser';

  @override
  String export_saved_to(String path) {
    return 'Saved to: $path';
  }

  @override
  String get export_not_supported =>
      'File export is not supported on this platform';

  @override
  String export_failed(String reason) {
    return 'Could not save the file: $reason';
  }
}
