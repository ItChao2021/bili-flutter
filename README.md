# Bili-Flutter

基于 `https://api.devio.org/uapi/swagger-ui.html`构建的规范化 Flutter 客户端项目。

**[打包操作手册](docs/打包操作手册.md)** · [GitHub 云端打包与下载](docs/打包操作手册.md#github-actions) · [Android 签名](docs/打包操作手册.md#signing) · [macOS 安装](docs/打包操作手册.md#macos) · [版本发布](docs/打包操作手册.md#release) · [故障排查](docs/打包操作手册.md#troubleshooting)

## 架构概览

```text
lib/
├── main.dart                     # 应用入口与 SharedPreferences 初始化
├── app.dart                      # MultiProvider 依赖注入与 MaterialApp.router
├── router/
│   └── app_router.dart           # GoRouter 声明式路由（4 Tab Shell + 详情/登录/注册）
├── core/
│   ├── config/app_config.dart    # 编译期环境变量配置（--dart-define）
│   ├── constants/api_endpoints.dart # 视频与账号接口路径常量
│   ├── network/                  # Dio 封装、拦截器、统一异常、Mock 降级数据源
│   ├── storage/                  # LocalStorage（boarding-pass / 用户名 / 深浅色主题）
│   ├── theme/                    # Material 3 浅色/深色主题与 ThemeController
│   ├── utils/                    # 数字与时长格式化工具
│   └── widgets/                  # 通用网络图、视频卡片、骨架屏、触底加载与状态页
├── data/
│   ├── models/                   # 不可变业务数据模型
│   └── repositories/             # 视频与账号数据仓库
└── features/
    ├── auth/                     # 登录页、注册页、小电视捂眼动画与 AuthController
    ├── shell/                    # 底部 4-Tab 导航壳
    ├── home/                     # 首页分类 Tab、推荐轮播 Banner、下拉刷新与触底自动分页
    ├── ranking/                  # 排行榜（最热 like / 最新 pubdate / 收藏 favorite）
    ├── favorite/                 # 我的收藏（含未登录鉴权拦截与取消收藏）
    ├── profile/                  # 个人中心（账号、5 项统计、收藏与深色模式）
    └── video_detail/             # 视频详情（16:9 播放器/倍速/拖拽、点赞/收藏、相关推荐）
```

## 应用接口清单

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

强制业务接口使用 Mock 数据（图片等外部资源仍可能需要网络）：

```bash
flutter run --dart-define=USE_MOCK=true
```

## 静态检查与测试

```bash
flutter analyze
flutter test
```

## GitHub Actions 云端自动打包（Android APK + Windows ZIP + macOS DMG）

**[下载最新版本](https://github.com/ItChao2021/bili-flutter/releases/latest)** · [Android APK](https://github.com/ItChao2021/bili-flutter/releases/latest/download/app-release.apk) · [Windows x64 ZIP](https://github.com/ItChao2021/bili-flutter/releases/latest/download/bili-flutter-windows-x64.zip) · [macOS DMG](https://github.com/ItChao2021/bili-flutter/releases/latest/download/bili-flutter-macos.dmg)

每次推送到 `main` 后，[工作流](.github/workflows/build.yml)会先检查代码并运行测试。三个平台全部打包成功后，GitHub 自动发布一条 `main-运行编号` 的公开 Release。推送 `v*` 标签仍可发布指定版本。[全部版本](https://github.com/ItChao2021/bili-flutter/releases)保留历史下载。

只想打体验包时，打开 [Build Android, Windows & macOS](https://github.com/ItChao2021/bili-flutter/actions/workflows/build.yml)，点击 **Run workflow**，选择 `main`，按需保留 `enable_mock_fallback=true`。手动运行分支只上传 **Artifacts**，下载后需先解压外层 ZIP。

Mac 用户打开 DMG，将 `bili_flutter.app` 拖到 Applications。当前体验包未使用 Developer ID 签名，也未经过 Apple 公证。未配置正式签名时，APK 使用调试证书。推送前请核对[接口参数](docs/打包操作手册.md#config)和[签名配置](docs/打包操作手册.md#signing)。
