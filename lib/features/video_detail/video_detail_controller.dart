import '../../core/network/api_exception.dart';
import '../../core/utils/safe_change_notifier.dart';
import '../../data/models/video_detail_model.dart';
import '../../data/models/video_model.dart';
import '../../data/repositories/video_repository.dart';

/// Controller for [VideoDetailPage] covering:
/// - `GET /fa/detail/{vid}`
/// - `POST / DELETE /fa/like/{vid}`
/// - `POST / DELETE /fa/favorite/{vid}`
class VideoDetailController extends SafeChangeNotifier {
  VideoDetailController({
    required VideoRepository repository,
    required this.vid,
    VideoModel? initialVideo,
  })  : _repository = repository,
        _initialVideo = initialVideo;

  final VideoRepository _repository;
  final String vid;
  final VideoModel? _initialVideo;

  VideoDetailModel? _detail;
  bool _isLoading = false;
  bool _isLikeBusy = false;
  bool _isFavoriteBusy = false;
  String? _errorMessage;

  VideoDetailModel? get detail => _detail;
  VideoModel? get video => _detail?.videoInfo ?? _initialVideo;
  bool get isLoading => _isLoading;
  bool get isLike => _detail?.isLike ?? false;
  bool get isFavorite => _detail?.isFavorite ?? false;
  List<VideoModel> get relatedVideos =>
      _detail?.videoList ?? const <VideoModel>[];
  String? get errorMessage => _errorMessage;

  /// Loads detail metadata (`videoInfo`, `isLike`, `isFavorite`, `videoList`).
  Future<void> load() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _detail = await _repository.fetchVideoDetail(vid);
    } on ApiException catch (e) {
      _errorMessage = e.message;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Toggles like state via `POST/DELETE /fa/like/{vid}` with optimistic UI.
  Future<bool> toggleLike() async {
    final current = _detail;
    if (current == null || _isLikeBusy) return false;
    _isLikeBusy = true;

    final nextLiked = !current.isLike;
    final nextCount =
        (current.videoInfo.like + (nextLiked ? 1 : -1)).clamp(0, 1 << 30);
    _detail = current.copyWith(
      isLike: nextLiked,
      videoInfo: current.videoInfo.copyWith(like: nextCount),
    );
    notifyListeners();

    try {
      await _repository.toggleLike(current.videoInfo.vid, liked: nextLiked);
      return nextLiked;
    } catch (_) {
      // Roll back optimistic mutation on error (e.g., NeedLoginException).
      _detail = current;
      notifyListeners();
      rethrow;
    } finally {
      _isLikeBusy = false;
    }
  }

  /// Toggles favorite state via `POST/DELETE /fa/favorite/{vid}` with optimistic UI.
  Future<bool> toggleFavorite() async {
    final current = _detail;
    if (current == null || _isFavoriteBusy) return false;
    _isFavoriteBusy = true;

    final nextFav = !current.isFavorite;
    final nextCount =
        (current.videoInfo.favorite + (nextFav ? 1 : -1)).clamp(0, 1 << 30);
    _detail = current.copyWith(
      isFavorite: nextFav,
      videoInfo: current.videoInfo.copyWith(favorite: nextCount),
    );
    notifyListeners();

    try {
      await _repository.toggleFavorite(
        current.videoInfo.vid,
        favorited: nextFav,
      );
      return nextFav;
    } catch (_) {
      _detail = current;
      notifyListeners();
      rethrow;
    } finally {
      _isFavoriteBusy = false;
    }
  }
}
