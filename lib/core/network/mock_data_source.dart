import '../../data/models/banner_model.dart';
import '../../data/models/category_model.dart';
import '../../data/models/home_model.dart';
import '../../data/models/notice_model.dart';
import '../../data/models/owner_model.dart';
import '../../data/models/profile_model.dart';
import '../../data/models/ranking_model.dart';
import '../../data/models/video_detail_model.dart';
import '../../data/models/video_model.dart';

/// Stateful local fallback dataset mirroring the `api.devio.org/uapi` schemas.
///
/// Activated only when [AppConfig.useMockOnly] is `true` or when
/// [AppConfig.enableMockFallback] recovers from missing course tokens / offline mode.
class MockDataSource {
  MockDataSource() {
    _videos = List<VideoModel>.of(_seedVideos);
    _likedVids = <String>{'BV1fa411x7A1', 'BV1fa411x7D4'};
    _favoriteVids = <String>{'BV1fa411x7A1', 'BV1fa411x7B2', 'BV1fa411x7F6'};
  }

  late final List<VideoModel> _videos;
  late final Set<String> _likedVids;
  late final Set<String> _favoriteVids;
  int _browsingCount = 89;

  static const List<CategoryModel> _categories = <CategoryModel>[
    CategoryModel(name: '推荐', count: 120),
    CategoryModel(name: '热门', count: 80),
    CategoryModel(name: '追番', count: 64),
    CategoryModel(name: '影视', count: 72),
    CategoryModel(name: '搞笑', count: 58),
    CategoryModel(name: '日常', count: 50),
    CategoryModel(name: '综合', count: 46),
    CategoryModel(name: '科技', count: 92),
    CategoryModel(name: '知识', count: 85),
  ];

  static const List<BannerModel> _banners = <BannerModel>[
    BannerModel(
      id: 'b1',
      sticky: 1,
      type: 'video',
      title: 'Flutter 3.x 高性能跨端实战 · 仿 B 站全栈架构解析',
      subtitle: 'Dio 拦截器封装 × GoRouter 路由栈 × 深浅色双主题',
      url: 'BV1fa411x7A1',
      cover: '',
      createTime: '2026-12-31 14:00',
    ),
    BannerModel(
      id: 'b2',
      sticky: 0,
      type: 'video',
      title: '2026 移动端跨端播放器内核深度横评',
      subtitle: 'VideoPlayer / MediaKit / 硬解渲染与首帧耗时实测',
      url: 'BV1fa411x7B2',
      cover: '',
      createTime: '2026-12-30 18:30',
    ),
    BannerModel(
      id: 'b3',
      sticky: 0,
      type: 'recommend',
      title: '系统公告：api.devio.org/uapi 全量接口联调指南',
      subtitle: '覆盖 12 个 FlutterBili 业务接口 + 3 个 Account 认证接口',
      url: 'https://api.devio.org/uapi/swagger-ui.html',
      cover: '',
      createTime: '2026-12-31 10:00',
    ),
  ];

  static const List<VideoModel> _seedVideos = <VideoModel>[
    VideoModel(
      id: '1',
      vid: 'BV1fa411x7A1',
      title: '【Flutter实战】从零打造高帧率仿B站App：Dio网络层与状态管理全解析',
      tname: '科技',
      url: '',
      cover: '',
      pubdate: 1798502400,
      desc:
          '本期视频完整拆解基于 api.devio.org/uapi 接口构建 Bili-Flutter 客户端的分层架构，涵盖 ApiClient 拦截器、GoRouter 嵌套导航、自动触底分页与深浅色主题持久化。',
      view: 284300,
      duration: 1458,
      owner: OwnerModel(name: 'Devio架构师', face: '', fans: 128400),
      reply: 1920,
      favorite: 9630,
      like: 18420,
      coin: 6120,
      share: 1450,
      createTime: '2026-12-29',
      size: 62400,
    ),
    VideoModel(
      id: '2',
      vid: 'BV1fa411x7B2',
      title: '为什么大厂都在重构跨端播放器？深度对比 VideoPlayer 与 MediaKit',
      tname: '科技',
      url: '',
      cover: '',
      pubdate: 1798588800,
      desc: '从纹理渲染、硬解码兼容性、首帧耗时与内存占用四个维度实测主流 Flutter 视频播放器插件。',
      view: 195600,
      duration: 1125,
      owner: OwnerModel(name: '极客研习社', face: '', fans: 86500),
      reply: 1240,
      favorite: 7420,
      like: 14200,
      coin: 4310,
      share: 980,
      createTime: '2026-12-30',
      size: 48200,
    ),
    VideoModel(
      id: '3',
      vid: 'BV1fa411x7C3',
      title: '【4K 60帧】赛博朋克雨夜东京漫步：霓虹与白噪音沉浸式体验',
      tname: '影视',
      url: '',
      cover: '',
      pubdate: 1798416000,
      desc: '全画幅手持记录新宿雨夜街头，无剪辑原声雨滴白噪音，适合写代码、学习或睡前放松。',
      view: 512000,
      duration: 1930,
      owner: OwnerModel(name: '光影捕手', face: '', fans: 342000),
      reply: 3410,
      favorite: 21500,
      like: 42800,
      coin: 12800,
      share: 5320,
      createTime: '2026-12-28',
      size: 128000,
    ),
    VideoModel(
      id: '4',
      vid: 'BV1fa411x7D4',
      title: '一集封神！10分钟动画看懂 Dart Isolate 并发模型与事件循环底层原理',
      tname: '知识',
      url: '',
      cover: '',
      pubdate: 1798675200,
      desc: '通过可视化动画清晰拆解 Microtask Queue、Event Queue 与 Isolate 间通信机制，彻底告别掉帧卡顿。',
      view: 163800,
      duration: 652,
      owner: OwnerModel(name: '码农可视化', face: '', fans: 219000),
      reply: 890,
      favorite: 11200,
      like: 15900,
      coin: 5200,
      share: 1120,
      createTime: '2026-12-31',
      size: 32500,
    ),
    VideoModel(
      id: '5',
      vid: 'BV1fa411x7E5',
      title: '当代程序员真实日常：改一行样式引发的生产事故复盘（笑到头掉）',
      tname: '搞笑',
      url: '',
      cover: '',
      pubdate: 1798329600,
      desc: '周五下午五点半上线一个小圆角改动，结果触发了意想不到的连锁反应… 各位引以为戒！',
      view: 782400,
      duration: 506,
      owner: OwnerModel(name: '秃头小分队', face: '', fans: 512000),
      reply: 6210,
      favorite: 15400,
      like: 68900,
      coin: 9100,
      share: 8740,
      createTime: '2026-12-27',
      size: 28400,
    ),
    VideoModel(
      id: '6',
      vid: 'BV1fa411x7F6',
      title: '【新番导视】2027 冬季必追 12 部高口碑动画前瞻，神仙打架来了！',
      tname: '追番',
      url: '',
      cover: '',
      pubdate: 1798588800,
      desc: '全面盘点即将开播的重磅续作与原创黑马新番，按制作班底与期待值分级推荐。',
      view: 924000,
      duration: 1000,
      owner: OwnerModel(name: '二次元观测站', face: '', fans: 645000),
      reply: 8420,
      favorite: 39800,
      like: 75200,
      coin: 18400,
      share: 6200,
      createTime: '2026-12-30',
      size: 54100,
    ),
    VideoModel(
      id: '7',
      vid: 'BV1fa411x7G7',
      title: '极简桌面改造 Vol.8：打造一台让写代码充满幸福感的开发工作站',
      tname: '日常',
      url: '',
      cover: '',
      pubdate: 1798243200,
      desc: '分享 5K 显示器挂灯搭配、隐藏式理线方案、静音轴键盘与极简桌搭清单。',
      view: 231000,
      duration: 845,
      owner: OwnerModel(name: '设计物语', face: '', fans: 174000),
      reply: 1580,
      favorite: 12800,
      like: 19300,
      coin: 4600,
      share: 2100,
      createTime: '2026-12-26',
      size: 41200,
    ),
    VideoModel(
      id: '8',
      vid: 'BV1fa411x7H8',
      title: 'Swagger OpenAPI 驱动 Flutter 工程实践：高规范分层架构指南',
      tname: '综合',
      url: '',
      cover: '',
      pubdate: 1798675200,
      desc: '基于 Swagger 文档规范化设计 Model、Repository、Controller 与 Router 的完整示范。',
      view: 142600,
      duration: 754,
      owner: OwnerModel(name: 'Flutter实验室', face: '', fans: 93200),
      reply: 740,
      favorite: 8940,
      like: 11800,
      coin: 3420,
      share: 1090,
      createTime: '2026-12-31',
      size: 36800,
    ),
  ];

  static const List<BannerModel> _notices = <BannerModel>[
    BannerModel(
      id: 'n1',
      sticky: 1,
      type: 'banner',
      title: 'FlutterBili API v1.0.1 接口服务运行正常',
      subtitle: '覆盖首页、排行榜、视频详情、点赞收藏、个人中心与通知接口。',
      url: 'https://api.devio.org/uapi/swagger-ui.html',
      cover: '',
      createTime: '2026-12-31 14:10',
    ),
    BannerModel(
      id: 'n2',
      sticky: 0,
      type: 'recommend',
      title: '已配置默认课程标识 course-flag=fa',
      subtitle: '可通过 --dart-define 注入真实的 AUTH_TOKEN 与 COURSE_FLAG 完成线上联调。',
      url: 'https://api.devio.org/uapi/swagger-ui.html',
      cover: '',
      createTime: '2026-12-31 12:00',
    ),
    BannerModel(
      id: 'n3',
      sticky: 0,
      type: 'recommend',
      title: '收藏列表与视频详情页支持状态实时联动',
      subtitle: '在详情页点赞或收藏视频后，收藏页与个人中心统计同步更新。',
      url: '',
      cover: '',
      createTime: '2026-12-30 19:30',
    ),
    BannerModel(
      id: 'n4',
      sticky: 0,
      type: 'recommend',
      title: '新课推荐：Flutter 高性能渲染与深色模式适配指南',
      subtitle: '前往「我的」页面职场进阶板块查看完整课程列表。',
      url: 'https://coding.imooc.com',
      cover: '',
      createTime: '2026-12-28 10:00',
    ),
  ];

  static const List<CourseModel> _courses = <CourseModel>[
    CourseModel(
      name: 'Flutter 架构师实战',
      cover: '',
      url: 'https://coding.imooc.com',
      group: 1,
    ),
    CourseModel(
      name: 'Dart 并发与性能调优',
      cover: '',
      url: 'https://coding.imooc.com',
      group: 1,
    ),
    CourseModel(
      name: '跨端播放器架构',
      cover: '',
      url: 'https://coding.imooc.com',
      group: 2,
    ),
    CourseModel(
      name: '多主题与深色模式',
      cover: '',
      url: 'https://coding.imooc.com',
      group: 2,
    ),
  ];

  static const List<BenefitModel> _benefits = <BenefitModel>[
    BenefitModel(name: '交流群', url: 'https://coding.imooc.com'),
    BenefitModel(name: '源码仓库', url: 'https://github.com'),
    BenefitModel(
      name: '接口文档',
      url: 'https://api.devio.org/uapi/swagger-ui.html',
    ),
  ];

  Future<HomeModel> getHome(
    String categoryName, {
    int pageIndex = 1,
    int pageSize = 10,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 220));
    final list = _pageVideos(categoryName, pageIndex);
    final isRecommend = categoryName == '推荐';
    return HomeModel(
      bannerList: isRecommend ? _banners : const <BannerModel>[],
      categoryList: isRecommend ? _categories : const <CategoryModel>[],
      videoList: list,
    );
  }

  Future<List<VideoModel>> getCategoryVideos(
    String categoryName, {
    int pageIndex = 1,
    int pageSize = 40,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 280));
    return _pageVideos(categoryName, pageIndex);
  }

  Future<VideoDetailModel> getVideoDetail(String vid) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    _browsingCount += 1;
    final current = _videos.firstWhere(
      (v) => v.vid == vid,
      orElse: () => _videos.first,
    );
    final related = _videos.where((v) => v.vid != current.vid).take(5).toList();
    return VideoDetailModel(
      isFavorite: _favoriteVids.contains(current.vid),
      isLike: _likedVids.contains(current.vid),
      videoInfo: current,
      videoList: related,
    );
  }

  Future<void> setLike(String vid, {required bool liked}) async {
    await Future<void>.delayed(const Duration(milliseconds: 120));
    final index = _videos.indexWhere((v) => v.vid == vid);
    if (liked && _likedVids.add(vid) && index != -1) {
      _videos[index] = _videos[index].copyWith(like: _videos[index].like + 1);
    } else if (!liked && _likedVids.remove(vid) && index != -1) {
      final next = (_videos[index].like - 1).clamp(0, 1 << 30);
      _videos[index] = _videos[index].copyWith(like: next);
    }
  }

  Future<void> setFavorite(String vid, {required bool favorited}) async {
    await Future<void>.delayed(const Duration(milliseconds: 120));
    final index = _videos.indexWhere((v) => v.vid == vid);
    if (favorited && _favoriteVids.add(vid) && index != -1) {
      _videos[index] =
          _videos[index].copyWith(favorite: _videos[index].favorite + 1);
    } else if (!favorited && _favoriteVids.remove(vid) && index != -1) {
      final next = (_videos[index].favorite - 1).clamp(0, 1 << 30);
      _videos[index] = _videos[index].copyWith(favorite: next);
    }
  }

  Future<RankingModel> getFavorites({
    int pageIndex = 1,
    int pageSize = 10,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 180));
    final favs = _videos.where((v) => _favoriteVids.contains(v.vid)).toList();
    if (pageIndex > 1) {
      return RankingModel(total: favs.length, list: const <VideoModel>[]);
    }
    return RankingModel(total: favs.length, list: favs);
  }

  Future<RankingModel> getRanking({
    required RankingSort sort,
    int pageIndex = 1,
    int pageSize = 40,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 220));
    if (pageIndex > 3) {
      return RankingModel(total: _videos.length, list: const <VideoModel>[]);
    }
    final items = pageIndex == 1
        ? List<VideoModel>.of(_videos)
        : _generateExtraPage('推荐', pageIndex);
    items.sort((a, b) {
      return switch (sort) {
        RankingSort.like => b.like.compareTo(a.like),
        RankingSort.favorite => b.favorite.compareTo(a.favorite),
        RankingSort.pubdate => b.pubdate.compareTo(a.pubdate),
      };
    });
    return RankingModel(total: _videos.length * 3, list: items);
  }

  Future<ProfileModel> getProfile({required String? userName}) async {
    await Future<void>.delayed(const Duration(milliseconds: 180));
    return ProfileModel(
      name: (userName != null && userName.isNotEmpty) ? userName : 'Flutter开发者',
      face: '',
      fans: 126,
      favorite: _favoriteVids.length,
      like: _likedVids.length,
      coin: 248,
      browsing: _browsingCount,
      bannerList: <BannerModel>[_notices.first],
      courseList: _courses,
      benefitList: _benefits,
    );
  }

  Future<NoticeListModel> getNoticeList({
    int pageIndex = 1,
    int pageSize = 10,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 180));
    if (pageIndex > 2) {
      return NoticeListModel(
        total: _notices.length,
        list: const <BannerModel>[],
      );
    }
    if (pageIndex == 1) {
      return NoticeListModel(total: _notices.length + 2, list: _notices);
    }
    return NoticeListModel(
      total: _notices.length + 2,
      list: <BannerModel>[
        BannerModel(
          id: 'n_p2_1',
          sticky: 0,
          type: 'recommend',
          title: '历史公告：Flutter 3.19 渲染性能优化说明',
          subtitle: '通过滚动触底自动加载第 $pageIndex 页通知数据。',
          url: '',
          cover: '',
          createTime: '2026-12-25 11:00',
        ),
        const BannerModel(
          id: 'n_p2_2',
          sticky: 0,
          type: 'recommend',
          title: '历史公告：Swagger 接口文档更新至 1.0.1',
          subtitle: '包含 12 个 FlutterBili 接口与 3 个 Account 接口。',
          url: 'https://api.devio.org/uapi/swagger-ui.html',
          cover: '',
          createTime: '2026-12-20 09:30',
        ),
      ],
    );
  }

  Future<List<BannerModel>> getNoticeBanner() async {
    await Future<void>.delayed(const Duration(milliseconds: 120));
    return <BannerModel>[_notices.first];
  }

  List<VideoModel> _pageVideos(String categoryName, int pageIndex) {
    if (pageIndex > 3) return const <VideoModel>[];
    if (pageIndex == 1) {
      if (categoryName == '推荐') return List<VideoModel>.of(_videos);
      if (categoryName == '热门') {
        return _videos.where((v) => v.view >= 180000).toList();
      }
      final matched = _videos.where((v) => v.tname == categoryName).toList();
      return matched.isNotEmpty ? matched : _videos.take(4).toList();
    }
    return _generateExtraPage(categoryName, pageIndex);
  }

  List<VideoModel> _generateExtraPage(String categoryName, int pageIndex) {
    const titles = <String>[
      '【Flutter 3.x 源码】Sliver 滑动吸顶与嵌套滚动原理深度拆解',
      '15分钟搞定高帧率列表：ListView.builder 与 AutomaticKeepAlive 实战',
      '【架构设计】如何优雅封装 Dio 拦截器实现 Token 自动注入？',
      'Flutter 状态管理横评：Provider 与 ChangeNotifier 最佳实践',
    ];
    final generated = <VideoModel>[];
    for (var i = 0; i < titles.length; i++) {
      final vid = 'BV1faP${pageIndex}x10$i';
      final existing = _videos.where((v) => v.vid == vid).firstOrNull;
      if (existing != null) {
        generated.add(existing);
        continue;
      }
      final item = VideoModel(
        id: '${pageIndex * 100 + i}',
        vid: vid,
        title: titles[i],
        tname: categoryName == '推荐' ? '科技' : categoryName,
        url: '',
        cover: '',
        pubdate: 1798675200 - (pageIndex * 86400) - (i * 3600),
        desc: '自动触底分页加载（pageIndex=$pageIndex）获取的视频，点击可体验点赞与收藏同步。',
        view: 72000 + (i * 26500) + (pageIndex * 3100),
        duration: 620 + i * 145,
        owner: OwnerModel(
          name: i.isEven ? 'Flutter匠人' : '移动架构笔记',
          face: '',
          fans: 58000 + i * 9400,
        ),
        reply: 410 + i * 130,
        favorite: 3200 + i * 890,
        like: 5800 + i * 1500,
        coin: 1400 + i * 420,
        share: 520 + i * 110,
        createTime: '2026-12-${29 - pageIndex}',
        size: 32000,
      );
      _videos.add(item);
      generated.add(item);
    }
    return generated;
  }
}
