/// All route locations in one place. Screens never build paths by hand.
abstract final class AppRoutes {
  static const String splash = '/';
  static const String home = '/home';
  static const String settings = '/home/settings';

  static String level(String levelId) => '/home/play/$levelId';
}
