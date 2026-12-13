/// Tunable numbers of the combo: finds made in quick succession score more.
class ComboRules {
  const ComboRules({
    this.window = const Duration(seconds: 4),
    this.pointsPerFind = 100,
    this.maxMultiplier = 5,
    this.timeBonusPerCombo = const Duration(seconds: 2),
  });

  /// Longest pause between two finds that keeps the combo going. Paused
  /// time does not count.
  final Duration window;

  /// Points for a find outside a combo.
  final int pointsPerFind;

  /// A find scores [pointsPerFind] times its place in the combo, up to this.
  final int maxMultiplier;

  /// With a clock, each find that continues a combo adds this much time.
  final Duration timeBonusPerCombo;
}
