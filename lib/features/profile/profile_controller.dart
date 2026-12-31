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

  Future<void> refresh() async {
    _isLoading = _profile == null;
    _errorMessage = null;
    notifyListeners();

    try {
      _profile = await _repository.fetchProfile();
    } on ApiException catch (e) {
      _errorMessage = e.message;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
