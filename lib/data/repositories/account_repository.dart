import '../../core/config/app_config.dart';
import '../../core/constants/api_endpoints.dart';
import '../../core/network/api_client.dart';
import '../../core/network/api_exception.dart';
import '../../core/storage/local_storage.dart';

/// 账号认证数据仓库，封装 Account 分组全部 3 个接口：
/// - `POST /user/login`（登录并持久化 `boarding-pass`）
/// - `POST /user/registration`（新用户注册）
/// - `POST /user/logout`（退出登录并清理本地凭证）
class AccountRepository {
  AccountRepository({
    required ApiClient apiClient,
    required LocalStorage storage,
  })  : _apiClient = apiClient,
        _storage = storage;

  final ApiClient _apiClient;
  final LocalStorage _storage;

  /// 账号密码登录：成功后自动将服务端返回的 `boarding-pass` 写入本地存储。
  Future<String> login({
    required String userName,
    required String password,
  }) async {
    if (AppConfig.useMockOnly) {
      return _saveMockLogin(userName);
    }
    try {
      final response = await _apiClient.post(
        ApiEndpoints.login,
        queryParameters: <String, dynamic>{
          'userName': userName,
          'password': password,
        },
      );
      final token = response.data?.toString() ?? '';
      if (token.isEmpty) {
        throw const ServerException('登录返回凭证为空');
      }
      await _storage.setBoardingPass(token);
      await _storage.setUserName(userName);
      return token;
    } on ApiException catch (e) {
      if (AppConfig.enableMockFallback &&
          (e is NeedAuthException || e is NetworkException)) {
        return _saveMockLogin(userName);
      }
      rethrow;
    }
  }

  /// 新用户注册：严格对应 Swagger 所需的 `imoocId`、`orderId` 与 `courseFlag`。
  Future<void> register({
    required String userName,
    required String password,
    required String imoocId,
    required String orderId,
    String courseFlag = AppConfig.courseFlag,
  }) async {
    if (AppConfig.useMockOnly) {
      await _saveMockLogin(userName);
      return;
    }
    try {
      await _apiClient.post(
        ApiEndpoints.registration,
        queryParameters: <String, dynamic>{
          'userName': userName,
          'password': password,
          'imoocId': imoocId,
          'orderId': orderId,
          'courseFlag': courseFlag,
        },
      );
    } on ApiException catch (e) {
      if (AppConfig.enableMockFallback &&
          (e is NeedAuthException || e is NetworkException)) {
        await _saveMockLogin(userName);
        return;
      }
      rethrow;
    }
  }

  /// 退出登录：无论远端接口是否超时，finally 都会确保清空本地登录凭证。
  Future<void> logout() async {
    try {
      if (!AppConfig.useMockOnly) {
        await _apiClient.post(ApiEndpoints.logout);
      }
    } on ApiException {
      // Clear local credentials even if remote logout fails due to expired token.
    } finally {
      await _storage.clearBoardingPass();
      await _storage.clearUserName();
    }
  }

  Future<String> _saveMockLogin(String userName) async {
    final token = 'mock_boarding_pass_${DateTime.now().millisecondsSinceEpoch}';
    await _storage.setBoardingPass(token);
    await _storage.setUserName(userName);
    return token;
  }
}
