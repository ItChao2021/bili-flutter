import '../../core/config/app_config.dart';
import '../../core/constants/api_endpoints.dart';
import '../../core/network/api_client.dart';
import '../../core/network/api_exception.dart';
import '../../core/network/mock_data_source.dart';
import '../../core/storage/local_storage.dart';
import '../models/ranking_model.dart';
import '../models/video_detail_model.dart';

/// 视频与互动数据仓库，封装 6 个核心接口：
/// - `GET /fa/detail/{vid}`（视频详情与相关推荐）
/// - `POST / DELETE /fa/like/{vid}`（点赞 / 取消点赞）
/// - `POST / DELETE /fa/favorite/{vid}`（收藏 / 取消收藏）
/// - `GET /fa/favorites`（我的收藏列表）
class VideoRepository {
  VideoRepository({
    required ApiClient apiClient,
    required MockDataSource mockDataSource,
    required LocalStorage storage,
  })  : _apiClient = apiClient,
        _mockDataSource = mockDataSource,
        _storage = storage;

  final ApiClient _apiClient;
  final MockDataSource _mockDataSource;
  final LocalStorage _storage;

  bool get _hasToken =>
      _storage.boardingPass != null && _storage.boardingPass!.isNotEmpty;

  /// 获取单个视频详情、当前用户点赞/收藏状态以及底部相关推荐列表。
  Future<VideoDetailModel> fetchVideoDetail(String vid) async {
    if (AppConfig.useMockOnly) {
      return _mockDataSource.getVideoDetail(vid);
    }
    try {
      final response = await _apiClient.get(ApiEndpoints.videoDetail(vid));
      if (response.data is Map<String, dynamic>) {
        return VideoDetailModel.fromJson(response.data as Map<String, dynamic>);
      }
      throw const ServerException('视频详情数据解析失败');
    } on ApiException catch (e) {
      if (AppConfig.enableMockFallback && e is! NeedLoginException) {
        return _mockDataSource.getVideoDetail(vid);
      }
      rethrow;
    }
  }

  /// 点赞或取消点赞（需登录态，未登录时直接抛出 [NeedLoginException]）。
  Future<void> toggleLike(String vid, {required bool liked}) async {
    if (!_hasToken) throw const NeedLoginException('请先登录后再点赞');
    if (AppConfig.useMockOnly) {
      return _mockDataSource.setLike(vid, liked: liked);
    }
    try {
      if (liked) {
        await _apiClient.post(ApiEndpoints.like(vid), needLogin: true);
      } else {
        await _apiClient.delete(ApiEndpoints.like(vid), needLogin: true);
      }
    } on ApiException catch (e) {
      if (AppConfig.enableMockFallback && e is! NeedLoginException) {
        return _mockDataSource.setLike(vid, liked: liked);
      }
      rethrow;
    }
  }

  /// 收藏或取消收藏（需登录态，未登录时直接抛出 [NeedLoginException]）。
  Future<void> toggleFavorite(String vid, {required bool favorited}) async {
    if (!_hasToken) throw const NeedLoginException('请先登录后再收藏');
    if (AppConfig.useMockOnly) {
      return _mockDataSource.setFavorite(vid, favorited: favorited);
    }
    try {
      if (favorited) {
        await _apiClient.post(ApiEndpoints.favorite(vid), needLogin: true);
      } else {
        await _apiClient.delete(ApiEndpoints.favorite(vid), needLogin: true);
      }
    } on ApiException catch (e) {
      if (AppConfig.enableMockFallback && e is! NeedLoginException) {
        return _mockDataSource.setFavorite(vid, favorited: favorited);
      }
      rethrow;
    }
  }

  /// 分页获取当前登录用户的收藏视频列表。
  Future<RankingModel> fetchFavorites({
    int pageIndex = 1,
    int pageSize = 10,
  }) async {
    if (!_hasToken) throw const NeedLoginException('登录后查看云端收藏视频');
    if (AppConfig.useMockOnly) {
      return _mockDataSource.getFavorites(
        pageIndex: pageIndex,
        pageSize: pageSize,
      );
    }
    try {
      final response = await _apiClient.get(
        ApiEndpoints.favorites,
        queryParameters: <String, dynamic>{
          'pageIndex': pageIndex,
          'pageSize': pageSize,
        },
        needLogin: true,
      );
      if (response.data is Map<String, dynamic>) {
        return RankingModel.fromJson(response.data as Map<String, dynamic>);
      }
      throw const ServerException('收藏列表数据解析失败');
    } on ApiException catch (e) {
      if (AppConfig.enableMockFallback && e is! NeedLoginException) {
        return _mockDataSource.getFavorites(
          pageIndex: pageIndex,
          pageSize: pageSize,
        );
      }
      rethrow;
    }
  }
}
