import 'dart:async';

import '../../core/network/api_exception.dart';
import '../../core/utils/safe_change_notifier.dart';
import '../../data/models/banner_model.dart';
import '../../data/models/notice_model.dart';
import '../../data/repositories/notice_repository.dart';

/// Manages Notice Center data (`GET /notice/banner` & `GET /notice`).
class NoticeController extends SafeChangeNotifier {
  NoticeController(this._repository);

  final NoticeRepository _repository;

  List<BannerModel> _bannerNotices = const <BannerModel>[];
  List<BannerModel> _notices = const <BannerModel>[];
  int _pageIndex = 1;
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _hasMore = true;
  String? _errorMessage;

  List<BannerModel> get bannerNotices => _bannerNotices;
  List<BannerModel> get notices => _notices;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get hasMore => _hasMore;
  String? get errorMessage => _errorMessage;

  /// Concurrently fetches pinned banner notices and page 1 of the notice feed.
  Future<void> refresh() async {
    _isLoading = _notices.isEmpty;
    _errorMessage = null;
    notifyListeners();

    try {
      final (banners, listResult) = await (
        _repository.fetchBannerNotices(),
        _repository.fetchNotices(pageIndex: 1),
      ).wait;
      _bannerNotices = banners;
      _notices = listResult.list;
      _pageIndex = 1;
      _hasMore = _notices.length < listResult.total;
    } on ApiException catch (e) {
      _errorMessage = e.message;
    } on ParallelWaitError<(List<BannerModel>?, NoticeListModel?),
        (AsyncError?, AsyncError?)> catch (e) {
      final firstError = (e.errors.$1 ?? e.errors.$2)?.error;
      _errorMessage =
          firstError is ApiException ? firstError.message : '通知加载失败';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Appends the next page of system notices via `GET /notice`.
  Future<void> loadMore() async {
    if (_isLoadingMore || _isLoading || !_hasMore) return;
    _isLoadingMore = true;
    notifyListeners();

    final nextPage = _pageIndex + 1;
    try {
      final result = await _repository.fetchNotices(pageIndex: nextPage);
      final existing = _notices.map((n) => n.id).toSet();
      final unique =
          result.list.where((n) => !existing.contains(n.id)).toList();
      _notices = <BannerModel>[..._notices, ...unique];
      _pageIndex = nextPage;
      _hasMore = unique.isNotEmpty;
    } on ApiException {
      // Preserve existing notices on pagination error.
    } finally {
      _isLoadingMore = false;
      notifyListeners();
    }
  }
}
