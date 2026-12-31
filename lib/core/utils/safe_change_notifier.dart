import 'package:flutter/foundation.dart';

/// 带销毁防护的 [ChangeNotifier] 基类：
/// 避免异步请求返回时页面已经销毁，直接调用 [notifyListeners] 引发异常。
abstract class SafeChangeNotifier extends ChangeNotifier {
  bool _disposed = false;

  /// 当前控制器是否已被销毁。
  bool get isDisposed => _disposed;

  @override
  void notifyListeners() {
    if (_disposed) return;
    super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
