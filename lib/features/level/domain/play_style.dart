/// How a level asks for its objects. Like the difficulty it follows from
/// the level's place in the game, so everyone meets the same styles in the
/// same order; the first levels are always plain, while the game is new.
enum PlayStyle {
  /// The list shows each object's picture.
  normal('Normal', intro: ''),

  /// The scene is dark but for a light where the finger last was.
  flashlight(
    'El Feneri',
    intro:
        'Işıklar söndü! Parmağını sahnede gezdir, '
        'fenerin aydınlattığı yerde nesneleri bul.',
  );

  const PlayStyle(this.label, {required this.intro});

  /// Name shown to the player.
  final String label;

  /// What the card at the start of such a level says.
  final String intro;

  /// Levels before this number are always [normal].
  static const int firstStyled = 4;

  /// The style of the level played [number]th (from 1) in the game.
  static PlayStyle forNumber(int number) {
    if (number < firstStyled) return normal;
    if (number % 7 == 0) return flashlight;
    return normal;
  }
}
