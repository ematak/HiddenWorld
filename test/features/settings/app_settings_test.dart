import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_world/features/settings/domain/app_settings.dart';

void main() {
  test('everything is on by default', () {
    expect(AppSettings.fromStored(const {}), const AppSettings());
  });

  test('stored choices are read back', () {
    final settings = AppSettings.fromStored(const {
      SettingKeys.soundEffects: 'false',
      SettingKeys.music: 'true',
      SettingKeys.haptics: 'false',
    });
    expect(settings.soundEffects, isFalse);
    expect(settings.music, isTrue);
    expect(settings.haptics, isFalse);
  });

  test('a damaged value falls back to the default', () {
    expect(
      AppSettings.fromStored(const {SettingKeys.music: 'maybe'}).music,
      isTrue,
    );
  });
}
