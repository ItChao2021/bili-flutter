import '../../core/network/api_exception.dart';
import '../../core/utils/safe_change_notifier.dart';
import '../../data/models/video_model.dart';
import '../../data/repositories/video_repository.dart';

/// Manages the user's favorites list (`GET /fa/favorites` & `DELETE /fa/favorite/{vid}`).
class FavoriteController extends SafeChangeNotifier {
  FavoriteController(this._repository);

  final VideoRepository _repository;

  List<VideoModel> _videos = const <VideoModel>[];
  int _pageIndex = 1;
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _hasMore = true;
  bool _needLogin = false;
  String? _errorMessage;

  List<VideoModel> get videos => _videos;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get hasMore => _hasMore;
  bool get needLogin => _needLogin;
  String? get errorMessage => _errorMessage;

  int _generation = 0;
  void clear() {
    _generation++;
    _videos = const [];
    _errorMessage = null;
    _isLoading = _isLoadingMore = false;
    _needLogin = true;
    notifyListeners();
  }

  Future<void> restoreFavorite(String vid) async {
    await _repository.toggleFavorite(vid, favorited: true);
    await refresh();
  }

  /// Reloads page 1 of the user's favorites, flagging [needLogin] on HTTP 401.
  Future<void> refresh() async {
    final generation = ++_generation;
    _isLoadingMore = false;
    _isLoading = _videos.isEmpty;
    _needLogin = false;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _repository.fetchFavorites(pageIndex: 1);
      if (generation != _generation) return;
      _videos = result.list;
      _pageIndex = 1;
      _hasMore = result.list.length < result.total;
    } on NeedLoginException {
      if (generation != _generation) return;
      _videos = const <VideoModel>[];
      _needLogin = true;
    } on ApiException catch (e) {
      if (generation == _generation) _errorMessage = e.message;
    } finally {
      if (generation == _generation) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  /// Appends subsequent pages of favorited videos when scrolling near the bottom.
  Future<void> loadMore() async {
    if (_isLoadingMore || _isLoading || !_hasMore || _needLogin) return;
    _isLoadingMore = true;
    notifyListeners();

    final generation = _generation;
    final nextPage = _pageIndex + 1;
    try {
      final result = await _repository.fetchFavorites(pageIndex: nextPage);
      if (generation != _generation) return;
      final existing = _videos.map((v) => v.vid).toSet();
      final unique =
          result.list.where((v) => !existing.contains(v.vid)).toList();
      _videos = <VideoModel>[..._videos, ...unique];
      _pageIndex = nextPage;
      _hasMore = unique.isNotEmpty;
    } on ApiException {
      // Ignore transient pagination error and keep current items visible.
    } finally {
      if (generation == _generation) {
        _isLoadingMore = false;
        notifyListeners();
      }
    }
  }

  /// Removes a video via `DELETE /fa/favorite/{vid}` and updates local state.
  Future<void> removeFavorite(String vid) async {
    await _repository.toggleFavorite(vid, favorited: false);
    _videos = _videos.where((v) => v.vid != vid).toList();
    notifyListeners();
  }
}
