import '../../../core/database/app_database.dart';
import '../domain/app_settings.dart';

abstract interface class SettingsRepository {
  Stream<AppSettings> watch();

  /// Stores one on/off setting under [key] (see [SettingKeys]).
  Future<void> setFlag(String key, {required bool enabled});
}

class DriftSettingsRepository implements SettingsRepository {
  DriftSettingsRepository(this._db);

  final AppDatabase _db;

  @override
  Stream<AppSettings> watch() =>
      _db.watchSettings().map(AppSettings.fromStored);

  @override
  Future<void> setFlag(String key, {required bool enabled}) =>
      _db.writeSetting(key, '$enabled');
}
