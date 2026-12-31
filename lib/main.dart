import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/storage/local_storage.dart';

/// 应用主入口：初始化 Flutter 绑定与本地持久化存储后启动根组件。
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // 初始化 SharedPreferences，用于读取登录凭证（boarding-pass）与深浅色主题设置
  final prefs = await SharedPreferences.getInstance();
  final storage = LocalStorage(prefs);
  runApp(BiliApp(storage: storage));
}
