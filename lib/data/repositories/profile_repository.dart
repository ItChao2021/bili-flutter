import '../../core/config/app_config.dart';
import '../../core/constants/api_endpoints.dart';
import '../../core/network/api_client.dart';
import '../../core/network/api_exception.dart';
import '../../core/network/mock_data_source.dart';
import '../../core/storage/local_storage.dart';
import '../models/profile_model.dart';

/// 个人中心数据仓库，封装 `GET /fa/profile`。
class ProfileRepository {
  ProfileRepository({
    required ApiClient apiClient,
    required MockDataSource mockDataSource,
    required LocalStorage storage,
  })  : _apiClient = apiClient,
        _mockDataSource = mockDataSource,
        _storage = storage;

  final ApiClient _apiClient;
  final MockDataSource _mockDataSource;
  final LocalStorage _storage;

  /// 拉取个人中心统计数据、顶部通知 Banner、职场进阶课程与增值服务配置。
  Future<ProfileModel> fetchProfile() async {
    if (AppConfig.useMockOnly) {
      return _mockDataSource.getProfile(userName: _storage.userName);
    }
    try {
      final response = await _apiClient.get(ApiEndpoints.profile);
      if (response.data is Map<String, dynamic>) {
        return ProfileModel.fromJson(response.data as Map<String, dynamic>);
      }
      throw const ServerException('个人中心数据解析失败');
    } on ApiException catch (e) {
      if (AppConfig.enableMockFallback && e is! NeedLoginException) {
        return _mockDataSource.getProfile(userName: _storage.userName);
      }
      rethrow;
    }
  }
}
