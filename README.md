# Bili-Flutter

基于 `https://api.devio.org/uapi/swagger-ui.html`（**FlutterBili 12 个业务接口 + Account 3 个认证接口**）构建的规范化 Flutter 客户端项目。

## 架构概览

```text
lib/
├── main.dart                     # 应用入口与 SharedPreferences 初始化
├── app.dart                      # MultiProvider 依赖注入与 MaterialApp.router
├── router/
│   └── app_router.dart           # GoRouter 声明式路由（4 Tab Shell + 详情/通知/登录/注册）
├── core/
│   ├── config/app_config.dart    # 编译期环境变量配置（--dart-define）
│   ├── constants/api_endpoints.dart # 全部 15 个 Swagger 路径常量
│   ├── network/                  # Dio 封装、拦截器、统一异常、Mock 降级数据源
│   ├── storage/                  # LocalStorage（boarding-pass / 用户名 / 深浅色主题）
│   ├── theme/                    # Material 3 浅色/深色主题与 ThemeController
│   ├── utils/                    # 数字与时长格式化工具
│   └── widgets/                  # 通用网络图、视频卡片、骨架屏、触底加载与状态页
├── data/
│   ├── models/                   # 不可变业务数据模型
│   └── repositories/             # 严格对齐 15 个 Swagger 接口的数据仓库
└── features/
    ├── auth/                     # 登录页、注册页、小电视捂眼动画与 AuthController
    ├── shell/                    # 底部 4-Tab 导航壳
    ├── home/                     # 首页分类 Tab、推荐轮播 Banner、下拉刷新与触底自动分页
    ├── ranking/                  # 排行榜（最热 like / 最新 pubdate / 收藏 favorite）
    ├── favorite/                 # 我的收藏（含未登录鉴权拦截与取消收藏）
    ├── profile/                  # 个人中心（5项统计、通知横幅、课程、增值服务、深色模式）
    ├── video_detail/             # 视频详情（16:9 播放器/倍速/拖拽、点赞/收藏、相关推荐）
    └── notice/                   # 通知中心（Banner 通知 + 分页通知列表）
```

## 接口覆盖清单 (15 / 15)

| Method | Path (`/uapi`) | Repository | 页面 |
| --- | --- | --- | --- |
| `GET` | `/fa/home/{categoryName}` | `HomeRepository` | 首页 |
| `GET` | `/fa/videos/{categoryName}` | `HomeRepository` | 首页触底分页 |
| `GET` | `/fa/detail/{vid}` | `VideoRepository` | 视频详情 |
| `POST` / `DELETE` | `/fa/like/{vid}` | `VideoRepository` | 视频详情 |
| `POST` / `DELETE` | `/fa/favorite/{vid}` | `VideoRepository` | 视频详情 / 收藏页 |
| `GET` | `/fa/favorites` | `VideoRepository` | 收藏页 |
| `GET` | `/fa/ranking` | `RankingRepository` | 排行榜 |
| `GET` | `/fa/profile` | `ProfileRepository` | 我的 |
| `GET` | `/notice` | `NoticeRepository` | 通知中心 |
| `GET` | `/notice/banner` | `NoticeRepository` | 通知中心 / 个人中心 |
| `POST` | `/user/login` | `AccountRepository` | 登录页 |
| `POST` | `/user/registration` | `AccountRepository` | 注册页 |
| `POST` | `/user/logout` | `AccountRepository` | 我的 |

## 运行与联调配置

直接运行（当未配置 `AUTH_TOKEN` 或离线时，默认平滑降级到本地 Mock 数据以便即刻预览）：

```bash
flutter run
```

接入真实 `api.devio.org/uapi` 接口并关闭 Mock 降级：

```bash
flutter run \
  --dart-define=COURSE_FLAG=fa \
  --dart-define=AUTH_TOKEN=你的auth_token \
  --dart-define=ENABLE_MOCK_FALLBACK=false
```

强制纯离线 Mock 模式运行：

```bash
flutter run --dart-define=USE_MOCK=true
```

## 静态检查与测试

```bash
flutter analyze
flutter test
```

## GitHub Actions 云端自动打包（Android APK + Windows ZIP）

项目已内置 [.github/workflows/build.yml](.github/workflows/build.yml)：

1. 将代码推送到 GitHub 仓库的 `main` / `master` 分支，或在 GitHub 仓库 `Actions -> Build Android & Windows` 点击 **Run workflow** 手动触发；
2. 流程会自动执行 `dart format` 检查、`flutter analyze` 和 `flutter test`，通过后并行打包：
   - **Android**：`bili-flutter-android-apk`（内含 `app-release.apk`）
   - **Windows x64**：`bili-flutter-windows-x64`（内含 `bili-flutter-windows-x64.zip`，解压后双击 `bili_flutter.exe` 运行）
3. 如需接入真实线上接口或配置正式 Android 签名，在 GitHub 仓库 `Settings -> Secrets and variables -> Actions` 中添加以下 Secrets（不填则自动打包可体验的演示版）：
   - `COURSE_FLAG`（可选，默认 `fa`）
   - `AUTH_TOKEN`（真实接口鉴权 token）
   - `ANDROID_KEYSTORE_BASE64`、`ANDROID_KEY_ALIAS`、`ANDROID_KEY_PASSWORD`、`ANDROID_STORE_PASSWORD`（可选，Android 正式签名）
4. 推送 `v*` 标签（如 `git tag v1.0.0 && git push origin v1.0.0`）时，会自动创建 **GitHub Release** 并附上 APK 与 Windows ZIP 安装包。
