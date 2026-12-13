/// The player's preferences. Unknown or missing values fall back to the
/// defaults, so a save from an older version always reads.
class AppSettings {
  const AppSettings({
    this.soundEffects = true,
    this.music = true,
    this.haptics = true,
    this.adsRemoved = false,
  });

  /// Reads the stored key/value pairs.
  factory AppSettings.fromStored(Map<String, String> stored) {
    const defaults = AppSettings();
    bool read(String key, bool fallback) => switch (stored[key]) {
      'true' => true,
      'false' => false,
      _ => fallback,
    };
    return AppSettings(
      soundEffects: read(SettingKeys.soundEffects, defaults.soundEffects),
      music: read(SettingKeys.music, defaults.music),
      haptics: read(SettingKeys.haptics, defaults.haptics),
      adsRemoved: read(SettingKeys.adsRemoved, defaults.adsRemoved),
    );
  }

  final bool soundEffects;
  final bool music;
  final bool haptics;

  /// "Remove ads" was bought: no full-screen ads between levels. Rewarded
  /// ads stay, since the player chooses them.
  final bool adsRemoved;

  @override
  bool operator ==(Object other) =>
      other is AppSettings &&
      other.soundEffects == soundEffects &&
      other.music == music &&
      other.haptics == haptics &&
      other.adsRemoved == adsRemoved;

  @override
  int get hashCode => Object.hash(soundEffects, music, haptics, adsRemoved);
}

/// Storage keys; never rename, or players lose their choice.
abstract final class SettingKeys {
  static const String soundEffects = 'sound_effects';
  static const String music = 'music';
  static const String haptics = 'haptics';
  static const String adsRemoved = 'ads_removed';
}
