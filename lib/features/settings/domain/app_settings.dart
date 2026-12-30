/// The player's preferences. Unknown or missing values fall back to the
/// defaults, so a save from an older version always reads.
class AppSettings {
  const AppSettings({
    this.soundEffects = true,
    this.music = true,
    this.haptics = true,
    this.adsRemoved = false,
    this.reminders = true,
    this.remindersAsked = false,
    this.journeyWelcomed = false,
    this.returning = false,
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
      reminders: read(SettingKeys.reminders, defaults.reminders),
      remindersAsked: read(SettingKeys.remindersAsked, defaults.remindersAsked),
      journeyWelcomed: read(
        SettingKeys.journeyWelcomed,
        defaults.journeyWelcomed,
      ),
      returning: read(SettingKeys.returning, defaults.returning),
    );
  }

  final bool soundEffects;
  final bool music;
  final bool haptics;

  /// "Remove ads" was bought: no full-screen ads between levels. Rewarded
  /// ads stay, since the player chooses them.
  final bool adsRemoved;

  /// Reminders while the game is closed: the daily gift, invitations.
  final bool reminders;

  /// The game has asked once whether it may send reminders.
  final bool remindersAsked;

  /// The card that opens the journey over the map has been read.
  final bool journeyWelcomed;

  /// Played the game before its levels moved to the historical places.
  final bool returning;

  @override
  bool operator ==(Object other) =>
      other is AppSettings &&
      other.soundEffects == soundEffects &&
      other.music == music &&
      other.haptics == haptics &&
      other.adsRemoved == adsRemoved &&
      other.reminders == reminders &&
      other.remindersAsked == remindersAsked &&
      other.journeyWelcomed == journeyWelcomed &&
      other.returning == returning;

  @override
  int get hashCode => Object.hash(
    soundEffects,
    music,
    haptics,
    adsRemoved,
    reminders,
    remindersAsked,
    journeyWelcomed,
    returning,
  );
}

/// Storage keys; never rename, or players lose their choice.
abstract final class SettingKeys {
  static const String soundEffects = 'sound_effects';
  static const String music = 'music';
  static const String haptics = 'haptics';
  static const String adsRemoved = 'ads_removed';
  static const String reminders = 'reminders';
  static const String remindersAsked = 'reminders_asked';
  static const String journeyWelcomed = 'journey_opened';
  static const String returning = 'returning_player';
}
