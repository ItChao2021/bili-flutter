import '../../core/config/app_config.dart';
import '../../core/constants/api_endpoints.dart';
import '../../core/network/api_client.dart';
import '../../core/network/api_exception.dart';
import '../../core/network/mock_data_source.dart';
import '../models/banner_model.dart';
import '../models/notice_model.dart';

/// 通知中心数据仓库，封装 `GET /notice`（通知列表）与 `GET /notice/banner`（置顶通知）。
class NoticeRepository {
  NoticeRepository({
    required ApiClient apiClient,
    required MockDataSource mockDataSource,
  })  : _apiClient = apiClient,
        _mockDataSource = mockDataSource;

  final ApiClient _apiClient;
  final MockDataSource _mockDataSource;

  /// 分页获取系统通知列表。
  Future<NoticeListModel> fetchNotices({
    int pageIndex = 1,
    int pageSize = 10,
  }) async {
    if (AppConfig.useMockOnly) {
      return _mockDataSource.getNoticeList(
        pageIndex: pageIndex,
        pageSize: pageSize,
      );
    }
    try {
      final response = await _apiClient.get(
        ApiEndpoints.notice,
        queryParameters: <String, dynamic>{
          'pageIndex': pageIndex,
          'pageSize': pageSize,
        },
      );
      if (response.data is Map<String, dynamic>) {
        return NoticeListModel.fromJson(response.data as Map<String, dynamic>);
      }
      throw const ServerException('通知列表解析失败');
    } on ApiException catch (e) {
      if (AppConfig.enableMockFallback && e is! NeedLoginException) {
        return _mockDataSource.getNoticeList(
          pageIndex: pageIndex,
          pageSize: pageSize,
        );
      }
      rethrow;
    }
  }

  /// 获取顶部 Banner 展示的置顶通知。
  Future<List<BannerModel>> fetchBannerNotices() async {
    if (AppConfig.useMockOnly) {
      return _mockDataSource.getNoticeBanner();
    }
    try {
      final response = await _apiClient.get(ApiEndpoints.noticeBanner);
      final raw = response.data;
      if (raw is List<dynamic>) {
        return raw
            .whereType<Map<String, dynamic>>()
            .map(BannerModel.fromJson)
            .toList();
      }
      if (raw is Map<String, dynamic>) {
        final list = raw['list'] as List<dynamic>? ?? const <dynamic>[];
        return list
            .whereType<Map<String, dynamic>>()
            .map(BannerModel.fromJson)
            .toList();
      }
      return const <BannerModel>[];
    } on ApiException catch (e) {
      if (AppConfig.enableMockFallback && e is! NeedLoginException) {
        return _mockDataSource.getNoticeBanner();
      }
      rethrow;
    }
  }
}
