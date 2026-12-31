import '../../core/network/api_exception.dart';
import '../../core/utils/safe_change_notifier.dart';
import '../../data/models/ranking_model.dart';
import '../../data/models/video_model.dart';
import '../../data/repositories/ranking_repository.dart';

class RankingTabState {
  const RankingTabState({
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

  RankingTabState copyWith({
    List<VideoModel>? videos,
    int? pageIndex,
    bool? isInitialLoading,
    bool? isLoadingMore,
    bool? hasMore,
    String? errorMessage,
    bool clearError = false,
  }) {
    return RankingTabState(
      videos: videos ?? this.videos,
      pageIndex: pageIndex ?? this.pageIndex,
      isInitialLoading: isInitialLoading ?? this.isInitialLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasMore: hasMore ?? this.hasMore,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

/// Manages the 3 Ranking tabs (`like`, `pubdate`, `favorite`) with pagination.
class RankingController extends SafeChangeNotifier {
  RankingController(this._repository);

  final RankingRepository _repository;
  final Map<RankingSort, RankingTabState> _tabs =
      <RankingSort, RankingTabState>{};

  RankingTabState stateFor(RankingSort sort) =>
      _tabs[sort] ?? const RankingTabState();

  /// Lazily initializes a ranking tab (`like`, `pubdate`, or `favorite`).
  Future<void> ensureLoaded(RankingSort sort) async {
    final current = _tabs[sort];
    if (current != null &&
        (current.videos.isNotEmpty || current.isInitialLoading)) {
      return;
    }
    await refresh(sort);
  }

  /// Reloads page 1 of the specified ranking dimension.
  Future<void> refresh(RankingSort sort) async {
    final current = stateFor(sort);
    _tabs[sort] = current.copyWith(
      isInitialLoading: current.videos.isEmpty,
      clearError: true,
    );
    notifyListeners();

    try {
      final result = await _repository.fetchRanking(sort: sort, pageIndex: 1);
      _tabs[sort] = RankingTabState(
        videos: result.list,
        pageIndex: 1,
        hasMore: result.list.isNotEmpty && result.list.length < result.total,
      );
    } on ApiException catch (e) {
      _tabs[sort] = current.copyWith(
        isInitialLoading: false,
        errorMessage: e.message,
      );
    } finally {
      notifyListeners();
    }
  }

  /// Fetches and deduplicates the next page for the active ranking sort.
  Future<void> loadMore(RankingSort sort) async {
    final current = stateFor(sort);
    if (current.isLoadingMore || current.isInitialLoading || !current.hasMore) {
      return;
    }
    final nextPage = current.pageIndex + 1;
    _tabs[sort] = current.copyWith(isLoadingMore: true);
    notifyListeners();

    try {
      final result = await _repository.fetchRanking(
        sort: sort,
        pageIndex: nextPage,
      );
      final existing = current.videos.map((v) => v.vid).toSet();
      final unique =
          result.list.where((v) => !existing.contains(v.vid)).toList();
      _tabs[sort] = current.copyWith(
        videos: <VideoModel>[...current.videos, ...unique],
        pageIndex: nextPage,
        isLoadingMore: false,
        hasMore: unique.isNotEmpty,
      );
    } on ApiException {
      _tabs[sort] = current.copyWith(isLoadingMore: false);
    } finally {
      notifyListeners();
    }
  }
}
