import '../../features/gameplay/domain/game_mode.dart';

/// All route locations in one place. Screens never build paths by hand.
abstract final class AppRoutes {
  static const String splash = '/';
  static const String home = '/home';
  static const String settings = '/home/settings';

  static String world(String worldId) => '/home/worlds/$worldId';

  /// A level played in [mode]; classic, the default, keeps the URL short.
  static String level(
    String worldId,
    String levelId, {
    GameMode mode = GameMode.classic,
  }) {
    final path = '/home/worlds/$worldId/levels/$levelId';
    return mode == GameMode.classic ? path : '$path?mode=${mode.id}';
  }
}
