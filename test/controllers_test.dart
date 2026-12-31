import 'package:bili_flutter/core/network/api_client.dart';
import 'package:bili_flutter/core/network/api_exception.dart';
import 'package:bili_flutter/core/network/mock_data_source.dart';
import 'package:bili_flutter/core/storage/local_storage.dart';
import 'package:bili_flutter/data/models/ranking_model.dart';
import 'package:bili_flutter/data/repositories/home_repository.dart';
import 'package:bili_flutter/data/repositories/notice_repository.dart';
import 'package:bili_flutter/data/repositories/ranking_repository.dart';
import 'package:bili_flutter/data/repositories/video_repository.dart';
import 'package:bili_flutter/features/home/home_controller.dart';
import 'package:bili_flutter/features/notice/notice_controller.dart';
import 'package:bili_flutter/features/ranking/ranking_controller.dart';
import 'package:bili_flutter/features/video_detail/video_detail_controller.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A stubbed [Dio] adapter that immediately fails with connection error so
/// repositories deterministically exercise their mock fallback in offline tests.
class _OfflineAdapter implements HttpClientAdapter {
  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) {
    throw DioException(
      requestOptions: options,
      type: DioExceptionType.connectionError,
    );
  }
}

void main() {
  late LocalStorage storage;
  late ApiClient apiClient;
  late MockDataSource mockDataSource;

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final prefs = await SharedPreferences.getInstance();
    storage = LocalStorage(prefs);
    final dio = Dio(BaseOptions(baseUrl: 'https://api.devio.org/uapi'))
      ..httpClientAdapter = _OfflineAdapter();
    apiClient = ApiClient(storage: storage, dio: dio);
    mockDataSource = MockDataSource();
  });

  test('HomeController bootstraps categories, banners, and paginates',
      () async {
    final repo = HomeRepository(
      apiClient: apiClient,
      mockDataSource: mockDataSource,
    );
    final controller = HomeController(repo);

    await controller.initialize();
    expect(controller.categories.length, greaterThan(1));
    expect(controller.banners, isNotEmpty);

    final initialCount =
        controller.feedFor(HomeController.recommendCategory).videos.length;
    expect(initialCount, greaterThan(0));

    await controller.loadMore(HomeController.recommendCategory);
    final nextCount =
        controller.feedFor(HomeController.recommendCategory).videos.length;
    expect(nextCount, greaterThan(initialCount));

    // SafeChangeNotifier: calling notifyListeners after dispose must not throw
    controller.dispose();
    expect(controller.isDisposed, isTrue);
    expect(() => controller.notifyListeners(), returnsNormally);
  });

  test('VideoDetailController rolls back optimistic like when logged out',
      () async {
    final repo = VideoRepository(
      apiClient: apiClient,
      mockDataSource: mockDataSource,
      storage: storage,
    );
    final controller = VideoDetailController(
      repository: repo,
      vid: 'BV1fa411x7B2',
    );
    await controller.load();
    final beforeLike = controller.isLike;
    final beforeCount = controller.video!.like;

    await expectLater(
      controller.toggleLike(),
      throwsA(isA<NeedLoginException>()),
    );
    expect(controller.isLike, beforeLike);
    expect(controller.video!.like, beforeCount);

    // After logging in, toggleLike and toggleFavorite succeed
    await storage.setBoardingPass('test_token');
    final liked = await controller.toggleLike();
    expect(liked, !beforeLike);
    expect(controller.video!.like, beforeCount + (liked ? 1 : -1));

    controller.dispose();
  });

  test('RankingController & NoticeController load and paginate cleanly',
      () async {
    final rankingRepo = RankingRepository(
      apiClient: apiClient,
      mockDataSource: mockDataSource,
    );
    final rankingController = RankingController(rankingRepo);
    await rankingController.ensureLoaded(RankingSort.like);
    final firstPageCount =
        rankingController.stateFor(RankingSort.like).videos.length;
    expect(firstPageCount, greaterThan(0));

    await rankingController.loadMore(RankingSort.like);
    expect(
      rankingController.stateFor(RankingSort.like).videos.length,
      greaterThan(firstPageCount),
    );
    rankingController.dispose();

    final noticeRepo = NoticeRepository(
      apiClient: apiClient,
      mockDataSource: mockDataSource,
    );
    final noticeController = NoticeController(noticeRepo);
    await noticeController.refresh();
    expect(noticeController.bannerNotices, isNotEmpty);
    expect(noticeController.notices, isNotEmpty);
    final noticeCount = noticeController.notices.length;
    await noticeController.loadMore();
    expect(noticeController.notices.length, greaterThan(noticeCount));
    noticeController.dispose();
  });
}
