import '../../core/config/app_config.dart';
import '../../core/constants/api_endpoints.dart';
import '../../core/network/api_client.dart';
import '../../core/network/api_exception.dart';
import '../../core/network/mock_data_source.dart';
import '../models/ranking_model.dart';

/// 排行榜数据仓库，封装 `GET /fa/ranking`（支持按最热/最新/收藏排序分页）。
class RankingRepository {
  RankingRepository({
    required ApiClient apiClient,
    required MockDataSource mockDataSource,
  })  : _apiClient = apiClient,
        _mockDataSource = mockDataSource;

  final ApiClient _apiClient;
  final MockDataSource _mockDataSource;

  /// 按 [RankingSort] 排序维度分页拉取排行榜视频。
  Future<RankingModel> fetchRanking({
    required RankingSort sort,
    int pageIndex = 1,
    int pageSize = 40,
  }) async {
    if (AppConfig.useMockOnly) {
      return _mockDataSource.getRanking(
        sort: sort,
        pageIndex: pageIndex,
        pageSize: pageSize,
      );
    }
    try {
      final response = await _apiClient.get(
        ApiEndpoints.ranking,
        queryParameters: <String, dynamic>{
          'sort': sort.apiValue,
          'pageIndex': pageIndex,
          'pageSize': pageSize,
        },
      );
      if (response.data is Map<String, dynamic>) {
        return RankingModel.fromJson(response.data as Map<String, dynamic>);
      }
      throw const ServerException('排行榜数据解析失败');
    } on ApiException catch (e) {
      if (AppConfig.enableMockFallback && e is! NeedLoginException) {
        return _mockDataSource.getRanking(
          sort: sort,
          pageIndex: pageIndex,
          pageSize: pageSize,
        );
      }
      rethrow;
    }
  }
}
