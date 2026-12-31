import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import 'core/network/api_client.dart';
import 'core/network/mock_data_source.dart';
import 'core/storage/local_storage.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_controller.dart';
import 'data/repositories/account_repository.dart';
import 'data/repositories/home_repository.dart';
import 'data/repositories/notice_repository.dart';
import 'data/repositories/profile_repository.dart';
import 'data/repositories/ranking_repository.dart';
import 'data/repositories/video_repository.dart';
import 'features/auth/auth_controller.dart';
import 'features/favorite/favorite_controller.dart';
import 'features/home/home_controller.dart';
import 'features/notice/notice_controller.dart';
import 'features/profile/profile_controller.dart';
import 'features/ranking/ranking_controller.dart';
import 'router/app_router.dart';

/// Root application widget wiring repositories, controllers, theme, and router.
class BiliApp extends StatefulWidget {
  const BiliApp({
    super.key,
    required this.storage,
    this.apiClient,
    this.mockDataSource,
  });

  final LocalStorage storage;
  final ApiClient? apiClient;
  final MockDataSource? mockDataSource;

  @override
  State<BiliApp> createState() => _BiliAppState();
}

class _BiliAppState extends State<BiliApp> {
  late final GoRouter _router;
  late final ApiClient _apiClient;
  late final MockDataSource _mockDataSource;
  late final AccountRepository _accountRepository;
  late final HomeRepository _homeRepository;
  late final VideoRepository _videoRepository;
  late final RankingRepository _rankingRepository;
  late final ProfileRepository _profileRepository;
  late final NoticeRepository _noticeRepository;

  @override
  void initState() {
    super.initState();
    // 1. 初始化全局路由与网络客户端
    _router = AppRouter.create();
    _apiClient = widget.apiClient ?? ApiClient(storage: widget.storage);
    _mockDataSource = widget.mockDataSource ?? MockDataSource();

    // 2. 按业务模块组装全部 6 个数据仓库（对应 Swagger 15 个接口）
    _accountRepository = AccountRepository(
      apiClient: _apiClient,
      storage: widget.storage,
    );
    _homeRepository = HomeRepository(
      apiClient: _apiClient,
      mockDataSource: _mockDataSource,
    );
    _videoRepository = VideoRepository(
      apiClient: _apiClient,
      mockDataSource: _mockDataSource,
      storage: widget.storage,
    );
    _rankingRepository = RankingRepository(
      apiClient: _apiClient,
      mockDataSource: _mockDataSource,
    );
    _profileRepository = ProfileRepository(
      apiClient: _apiClient,
      mockDataSource: _mockDataSource,
      storage: widget.storage,
    );
    _noticeRepository = NoticeRepository(
      apiClient: _apiClient,
      mockDataSource: _mockDataSource,
    );
  }

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // 通过 MultiProvider 统一向下注入 Repository（只读）与 Controller（状态管理）
    return MultiProvider(
      providers: <SingleChildWidget>[
        Provider<LocalStorage>.value(value: widget.storage),
        Provider<AccountRepository>.value(value: _accountRepository),
        Provider<HomeRepository>.value(value: _homeRepository),
        Provider<VideoRepository>.value(value: _videoRepository),
        Provider<RankingRepository>.value(value: _rankingRepository),
        Provider<ProfileRepository>.value(value: _profileRepository),
        Provider<NoticeRepository>.value(value: _noticeRepository),
        ChangeNotifierProvider<ThemeController>(
          create: (_) => ThemeController(widget.storage),
        ),
        ChangeNotifierProvider<AuthController>(
          create: (_) => AuthController(
            accountRepository: _accountRepository,
            storage: widget.storage,
          ),
        ),
        ChangeNotifierProvider<HomeController>(
          create: (_) => HomeController(_homeRepository),
        ),
        ChangeNotifierProvider<RankingController>(
          create: (_) => RankingController(_rankingRepository),
        ),
        ChangeNotifierProvider<FavoriteController>(
          create: (_) => FavoriteController(_videoRepository),
        ),
        ChangeNotifierProvider<ProfileController>(
          create: (_) => ProfileController(_profileRepository),
        ),
        ChangeNotifierProvider<NoticeController>(
          create: (_) => NoticeController(_noticeRepository),
        ),
      ],
      child: Consumer<ThemeController>(
        builder: (context, themeController, _) {
          return MaterialApp.router(
            title: 'Bili-Flutter',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: themeController.themeMode,
            routerConfig: _router,
          );
        },
      ),
    );
  }
}
