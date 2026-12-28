/// Tunable numbers of the combo: finds made in quick succession are cheered,
/// and win time against a clock.
class ComboRules {
  const ComboRules({
    this.window = const Duration(seconds: 4),
    this.timeBonusPerCombo = const Duration(seconds: 2),
  });

  /// Longest pause between two finds that keeps the combo going. Paused
  /// time does not count.
  final Duration window;

  /// With a clock, each find that continues a combo adds this much time.
  final Duration timeBonusPerCombo;
}
