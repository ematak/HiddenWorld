/// All route locations in one place. Screens never build paths by hand.
abstract final class AppRoutes {
  static const String splash = '/';
  static const String home = '/home';
  static const String settings = '/settings';
  static const String store = '/store';
  static const String treasureRoad = '/home/road';
  static const String games = '/home/games';
  static const String dailyPuzzle = '/home/games/daily';
  static const String memoryGame = '/home/games/memory';
  static const String wordGame = '/home/games/words';

  static String level(String levelId) => '/home/play/$levelId';
}
