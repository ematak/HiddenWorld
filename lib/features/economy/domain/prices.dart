/// Gold prices of things the player can buy, in one place so they can be
/// tuned (and later served by remote config) without touching game code.
abstract final class Prices {
  /// One hint, used at once.
  static const int hint = 100;

  /// A pack of [hintPackSize] hints, kept for later levels: cheaper each.
  static const int hintPack = 450;
  static const int hintPackSize = 5;
}
