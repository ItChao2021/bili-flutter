import '../../core/config/app_config.dart';
import '../../core/storage/local_storage.dart';
import '../../core/utils/safe_change_notifier.dart';
import '../../data/repositories/account_repository.dart';

/// Global authentication state controller synced with [LocalStorage].
class AuthController extends SafeChangeNotifier {
  AuthController({
    required AccountRepository accountRepository,
    required LocalStorage storage,
  })  : _accountRepository = accountRepository,
        _storage = storage;

  final AccountRepository _accountRepository;
  final LocalStorage _storage;

  bool _isSubmitting = false;

  bool get isSubmitting => _isSubmitting;

  bool get isLoggedIn {
    final token = _storage.boardingPass;
    return token != null && token.isNotEmpty;
  }

  String get userName => _storage.userName ?? 'Flutter开发者';

  /// Authenticates via `POST /user/login` and persists the returned session token.
  Future<void> login({
    required String userName,
    required String password,
  }) async {
    _isSubmitting = true;
    notifyListeners();
    try {
      await _accountRepository.login(userName: userName, password: password);
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  /// Registers a new account via `POST /user/registration` and signs in.
  Future<void> register({
    required String userName,
    required String password,
    required String imoocId,
    required String orderId,
    String courseFlag = AppConfig.courseFlag,
  }) async {
    _isSubmitting = true;
    notifyListeners();
    try {
      await _accountRepository.register(
        userName: userName,
        password: password,
        imoocId: imoocId,
        orderId: orderId,
        courseFlag: courseFlag,
      );
      // Automatically log in after successful registration when no token was cached.
      if (!isLoggedIn) {
        await _accountRepository.login(userName: userName, password: password);
      }
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  /// Signs out remotely and clears local credentials from [LocalStorage].
  Future<void> logout() async {
    await _accountRepository.logout();
    notifyListeners();
  }
}
