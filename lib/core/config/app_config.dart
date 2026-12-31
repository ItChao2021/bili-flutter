import 'package:flutter/foundation.dart';

/// Application-wide configuration values.
///
/// Supports compile-time overrides via `--dart-define`:
/// - `API_BASE_URL`: Backend base URL (defaults to `https://api.devio.org/uapi`).
/// - `COURSE_FLAG`: Required `course-flag` header value (defaults to `fa`).
/// - `AUTH_TOKEN`: Optional `auth-token` header value for Devio uapi.
/// - `USE_MOCK`: Force local mock data source (`true` / `false`).
/// - `ENABLE_MOCK_FALLBACK`: Explicit override for fallback to local mock data.
///   Defaults to `true` in debug/profile builds and `false` in release builds.
abstract final class AppConfig {
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://api.devio.org/uapi',
  );

  static const String courseFlag = String.fromEnvironment(
    'COURSE_FLAG',
    defaultValue: 'fa',
  );

  static const String authToken = String.fromEnvironment(
    'AUTH_TOKEN',
    defaultValue: '',
  );

  static const bool useMockOnly = bool.fromEnvironment(
    'USE_MOCK',
    defaultValue: false,
  );

  static const bool _mockFallbackEnv = bool.fromEnvironment(
    'ENABLE_MOCK_FALLBACK',
    defaultValue: !kReleaseMode,
  );

  static bool get enableMockFallback => _mockFallbackEnv;

  static const Duration connectTimeout = Duration(seconds: 12);
  static const Duration receiveTimeout = Duration(seconds: 15);
}
