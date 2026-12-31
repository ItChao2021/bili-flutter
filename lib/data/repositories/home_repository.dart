import '../../core/config/app_config.dart';
import '../../core/constants/api_endpoints.dart';
import '../../core/network/api_client.dart';
import '../../core/network/api_exception.dart';
import '../../core/network/mock_data_source.dart';
import '../models/home_model.dart';
import '../models/video_model.dart';

/// 首页数据仓库，封装：
/// - `GET /fa/home/{categoryName}`（首页首屏，仅「推荐」返回 Banner 与分类列表）
/// - `GET /fa/videos/{categoryName}`（按分类分页加载更多视频）
class HomeRepository {
  HomeRepository({
    required ApiClient apiClient,
    required MockDataSource mockDataSource,
  })  : _apiClient = apiClient,
        _mockDataSource = mockDataSource;

  final ApiClient _apiClient;
  final MockDataSource _mockDataSource;

  /// 拉取首页指定分类的首屏数据（推荐分类包含 `bannerList` 与 `categoryList`）。
  Future<HomeModel> fetchHome(
    String categoryName, {
    int pageIndex = 1,
    int pageSize = 10,
  }) async {
    if (AppConfig.useMockOnly) {
      return _mockDataSource.getHome(
        categoryName,
        pageIndex: pageIndex,
        pageSize: pageSize,
      );
    }
    try {
      final response = await _apiClient.get(
        ApiEndpoints.home(categoryName),
        queryParameters: <String, dynamic>{
          'pageIndex': pageIndex,
          'pageSize': pageSize,
        },
      );
      if (response.data is Map<String, dynamic>) {
        return HomeModel.fromJson(response.data as Map<String, dynamic>);
      }
      throw const ServerException('首页数据解析失败');
    } on ApiException catch (e) {
      if (AppConfig.enableMockFallback && e is! NeedLoginException) {
        return _mockDataSource.getHome(
          categoryName,
          pageIndex: pageIndex,
          pageSize: pageSize,
        );
      }
      rethrow;
    }
  }

  /// 按分类与页码拉取视频列表，用于首页下滑触底自动分页。
  Future<List<VideoModel>> fetchCategoryVideos(
    String categoryName, {
    int pageIndex = 1,
    int pageSize = 40,
  }) async {
    if (AppConfig.useMockOnly) {
      return _mockDataSource.getCategoryVideos(
        categoryName,
        pageIndex: pageIndex,
        pageSize: pageSize,
      );
    }
    try {
      final response = await _apiClient.get(
        ApiEndpoints.videos(categoryName),
        queryParameters: <String, dynamic>{
          'pageIndex': pageIndex,
          'pageSize': pageSize,
        },
      );
      final raw = response.data;
      if (raw is Map<String, dynamic>) {
        final list = (raw['videoList'] ?? raw['list']) as List<dynamic>? ??
            const <dynamic>[];
        return list
            .whereType<Map<String, dynamic>>()
            .map(VideoModel.fromJson)
            .toList();
      }
      if (raw is List<dynamic>) {
        return raw
            .whereType<Map<String, dynamic>>()
            .map(VideoModel.fromJson)
            .toList();
      }
      return const <VideoModel>[];
    } on ApiException catch (e) {
      if (AppConfig.enableMockFallback && e is! NeedLoginException) {
        return _mockDataSource.getCategoryVideos(
          categoryName,
          pageIndex: pageIndex,
          pageSize: pageSize,
        );
      }
      rethrow;
    }
  }
}
