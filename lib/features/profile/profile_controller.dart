import '../../core/network/api_exception.dart';
import '../../core/utils/safe_change_notifier.dart';
import '../../data/models/profile_model.dart';
import '../../data/repositories/profile_repository.dart';

/// Manages Profile data fetched from `GET /fa/profile`.
class ProfileController extends SafeChangeNotifier {
  ProfileController(this._repository);

  final ProfileRepository _repository;

  ProfileModel? _profile;
  bool _isLoading = false;
  String? _errorMessage;

  ProfileModel? get profile => _profile;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  int _request = 0;

  void clear() {
    _request++;
    _profile = null;
    _errorMessage = null;
    _isLoading = false;
    notifyListeners();
  }

  Future<void> refresh() async {
    final request = ++_request;
    _isLoading = _profile == null;
    _errorMessage = null;
    notifyListeners();

    try {
      final profile = await _repository.fetchProfile();
      if (request == _request) _profile = profile;
    } on ApiException catch (e) {
      if (request == _request) _errorMessage = e.message;
    } finally {
      if (request == _request) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }
}
