/// Typed constants for all 15 Swagger endpoints (12 FlutterBili + 3 Account).
///
/// Base URL: `https://api.devio.org/uapi`
abstract final class ApiEndpoints {
  // ---- FlutterBili (12 endpoints) ----

  /// GET `/fa/home/{categoryName}`
  static String home(String categoryName) =>
      '/fa/home/${Uri.encodeComponent(categoryName)}';

  /// GET `/fa/videos/{categoryName}`
  static String videos(String categoryName) =>
      '/fa/videos/${Uri.encodeComponent(categoryName)}';

  /// GET `/fa/detail/{vid}`
  static String videoDetail(String vid) =>
      '/fa/detail/${Uri.encodeComponent(vid)}';

  /// POST / DELETE `/fa/like/{vid}`
  static String like(String vid) => '/fa/like/${Uri.encodeComponent(vid)}';

  /// POST / DELETE `/fa/favorite/{vid}`
  static String favorite(String vid) =>
      '/fa/favorite/${Uri.encodeComponent(vid)}';

  /// GET `/fa/favorites`
  static const String favorites = '/fa/favorites';

  /// GET `/fa/ranking`
  static const String ranking = '/fa/ranking';

  /// GET `/fa/profile`
  static const String profile = '/fa/profile';

  /// GET `/notice`
  static const String notice = '/notice';

  /// GET `/notice/banner`
  static const String noticeBanner = '/notice/banner';

  // ---- Account (3 endpoints) ----

  /// POST `/user/login`
  static const String login = '/user/login';

  /// POST `/user/registration`
  static const String registration = '/user/registration';

  /// POST `/user/logout`
  static const String logout = '/user/logout';
}
