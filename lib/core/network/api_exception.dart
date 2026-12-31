/// Base exception for all API and network layer failures.
sealed class ApiException implements Exception {
  const ApiException(this.message, {this.code});

  final String message;
  final int? code;

  @override
  String toString() => 'ApiException(code: $code, message: $message)';
}

/// Thrown when an endpoint requires authentication (HTTP 401 or code 401).
final class NeedLoginException extends ApiException {
  const NeedLoginException([super.message = '请先登录后再继续操作']) : super(code: 401);
}

/// Thrown when the server rejects `auth-token` / `course-flag` authorization.
final class NeedAuthException extends ApiException {
  const NeedAuthException([
    super.message = '接口鉴权失败，请检查 course-flag 或 auth-token',
  ]) : super(code: 403);
}

/// Thrown on connectivity, timeout, or DNS errors.
final class NetworkException extends ApiException {
  const NetworkException([super.message = '网络连接异常，请稍后重试', int? code])
      : super(code: code);
}

/// Thrown when the backend returns a non-zero business `code` or invalid payload.
final class ServerException extends ApiException {
  const ServerException(super.message, {super.code});
}
