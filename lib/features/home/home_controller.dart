import '../../core/network/api_exception.dart';
import '../../core/utils/safe_change_notifier.dart';
import '../../data/models/banner_model.dart';
import '../../data/models/category_model.dart';
import '../../data/models/video_model.dart';
import '../../data/repositories/home_repository.dart';

/// Holds per-category feed state for [HomePage].
class CategoryFeedState {
  const CategoryFeedState({
    this.videos = const <VideoModel>[],
    this.pageIndex = 1,
    this.isInitialLoading = false,
    this.isLoadingMore = false,
    this.hasMore = true,
    this.errorMessage,
  });

  final List<VideoModel> videos;
  final int pageIndex;
  final bool isInitialLoading;
  final bool isLoadingMore;
  final bool hasMore;
  final String? errorMessage;

  CategoryFeedState copyWith({
    List<VideoModel>? videos,
    int? pageIndex,
    bool? isInitialLoading,
    bool? isLoadingMore,
    bool? hasMore,
    String? errorMessage,
    bool clearError = false,
  }) {
    return CategoryFeedState(
      videos: videos ?? this.videos,
      pageIndex: pageIndex ?? this.pageIndex,
      isInitialLoading: isInitialLoading ?? this.isInitialLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasMore: hasMore ?? this.hasMore,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

/// Manages Home categories, recommendation banners, and per-tab infinite feeds.
class HomeController extends SafeChangeNotifier {
  HomeController(this._repository);

  final HomeRepository _repository;

  static const String recommendCategory = '推荐';

  List<CategoryModel> _categories = const <CategoryModel>[
    CategoryModel(name: recommendCategory, count: 0),
  ];
  List<BannerModel> _banners = const <BannerModel>[];
  final Map<String, CategoryFeedState> _feeds = <String, CategoryFeedState>{};
  bool _isBootstrapping = false;
  String? _bootstrapError;

  List<CategoryModel> get categories => _categories;
  List<BannerModel> get banners => _banners;
  bool get isBootstrapping => _isBootstrapping;
  String? get bootstrapError => _bootstrapError;

  CategoryFeedState feedFor(String categoryName) =>
      _feeds[categoryName] ?? const CategoryFeedState();

  List<VideoModel> search(String query) {
    final words = query.trim().toLowerCase().split(RegExp(r'\s+'));
    final seen = <String>{};
    return [
      for (final feed in _feeds.values)
        for (final video in feed.videos)
          if (seen.add(video.vid) &&
              words.every(
                '${video.title} ${video.owner.name} ${video.tname} ${video.vid}'
                    .toLowerCase()
                    .contains,
              ))
            video,
    ];
  }

  /// Loads the initial Recommended feed, banner list, and dynamic category tabs.
  Future<void> initialize() async {
    if (_isBootstrapping) return;
    _isBootstrapping = true;
    _bootstrapError = null;
    notifyListeners();

    try {
      final home = await _repository.fetchHome(recommendCategory, pageIndex: 1);
      if (home.categoryList.isNotEmpty) {
        final hasRecommend =
            home.categoryList.any((c) => c.name == recommendCategory);
        _categories = hasRecommend
            ? home.categoryList
            : <CategoryModel>[
                const CategoryModel(name: recommendCategory, count: 0),
                ...home.categoryList,
              ];
      }
      _banners = home.videoBanners;
      _feeds[recommendCategory] = CategoryFeedState(
        videos: home.videoList,
        pageIndex: 1,
        hasMore: home.videoList.isNotEmpty,
      );
    } on ApiException catch (e) {
      _bootstrapError = e.message;
    } finally {
      _isBootstrapping = false;
      notifyListeners();
    }
  }

  /// Lazily loads a category tab on first visit without refetching cached data.
  Future<void> ensureCategoryLoaded(String categoryName) async {
    if (categoryName == recommendCategory && _isBootstrapping) return;
    final current = _feeds[categoryName];
    if (current != null &&
        (current.videos.isNotEmpty || current.isInitialLoading)) {
      return;
    }
    await refreshCategory(categoryName);
  }

  /// Pull-to-refresh handler resetting the given category to page 1.
  Future<void> refreshCategory(String categoryName) async {
    final current = feedFor(categoryName);
    _feeds[categoryName] = current.copyWith(
      isInitialLoading: current.videos.isEmpty,
      clearError: true,
    );
    notifyListeners();

    try {
      final home = await _repository.fetchHome(categoryName, pageIndex: 1);
      if (categoryName == recommendCategory) {
        _banners = home.videoBanners;
        if (home.categoryList.isNotEmpty) _categories = home.categoryList;
      }
      _feeds[categoryName] = CategoryFeedState(
        videos: home.videoList,
        pageIndex: 1,
        hasMore: home.videoList.isNotEmpty,
      );
    } on ApiException catch (e) {
      _feeds[categoryName] = current.copyWith(
        isInitialLoading: false,
        errorMessage: e.message,
      );
    } finally {
      notifyListeners();
    }
  }

  /// Appends the next page via `GET /fa/videos/{categoryName}` and deduplicates by `vid`.
  Future<void> loadMore(String categoryName) async {
    final current = feedFor(categoryName);
    if (current.isLoadingMore || current.isInitialLoading || !current.hasMore) {
      return;
    }

    final nextPage = current.pageIndex + 1;
    _feeds[categoryName] = current.copyWith(isLoadingMore: true);
    notifyListeners();

    try {
      final more = await _repository.fetchCategoryVideos(
        categoryName,
        pageIndex: nextPage,
      );
      final existingVids = current.videos.map((v) => v.vid).toSet();
      final uniqueMore =
          more.where((v) => !existingVids.contains(v.vid)).toList();

      _feeds[categoryName] = current.copyWith(
        videos: <VideoModel>[...current.videos, ...uniqueMore],
        pageIndex: nextPage,
        isLoadingMore: false,
        hasMore: uniqueMore.isNotEmpty,
      );
    } on ApiException {
      _feeds[categoryName] = current.copyWith(isLoadingMore: false);
    } finally {
      notifyListeners();
    }
  }
}
