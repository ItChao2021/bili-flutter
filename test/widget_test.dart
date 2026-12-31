import 'package:bili_flutter/app.dart';
import 'package:bili_flutter/core/storage/local_storage.dart';
import 'package:bili_flutter/core/widgets/video_card.dart';
import 'package:bili_flutter/features/auth/widgets/bili_mascot_header.dart';
import 'package:bili_flutter/features/home/widgets/home_banner_carousel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('renders bottom tabs and enforces login guard on Favorites',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final prefs = await SharedPreferences.getInstance();
    final storage = LocalStorage(prefs);

    await tester.pumpWidget(BiliApp(storage: storage));
    await tester.pump(const Duration(milliseconds: 500));

    // Bottom navigation tabs should be rendered
    expect(find.text('首页'), findsWidgets);
    expect(find.text('排行'), findsOneWidget);
    expect(find.text('收藏'), findsOneWidget);
    expect(find.text('我的'), findsOneWidget);

    // Navigate to Favorites while logged out -> should display login prompt
    await tester.tap(find.text('收藏'));
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    expect(find.text('登录后查看收藏视频'), findsOneWidget);

    // Navigate to Login screen from Favorite guard button
    await tester.tap(find.text('立即登录'));
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    expect(find.text('登录 bilibili'), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(2));
  });

  testWidgets('BiliVideoPlayer enters and exits fullscreen cleanly',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final prefs = await SharedPreferences.getInstance();
    final storage = LocalStorage(prefs);

    await tester.pumpWidget(BiliApp(storage: storage));
    await tester.pumpAndSettle(const Duration(milliseconds: 600));

    // Open first video detail card from Home (scroll into view on 800x600 test canvas)
    final firstCard = find.byType(VideoGridCard).first;
    await tester.ensureVisible(firstCard);
    await tester.pumpAndSettle();
    await tester.tap(firstCard);
    await tester.pumpAndSettle(const Duration(milliseconds: 500));
    expect(find.byIcon(Icons.fullscreen_rounded), findsOneWidget);

    // Enter fullscreen
    await tester.tap(find.byIcon(Icons.fullscreen_rounded));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    expect(find.byIcon(Icons.fullscreen_exit_rounded), findsOneWidget);
    expect(find.text('退出全屏'), findsOneWidget);

    // Exit fullscreen
    await tester.tap(find.byIcon(Icons.fullscreen_exit_rounded));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    expect(find.byIcon(Icons.fullscreen_rounded), findsOneWidget);
  });

  testWidgets('switches to desktop sidebar and split detail on wide screens',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues(<String, Object>{});
    final prefs = await SharedPreferences.getInstance();
    final storage = LocalStorage(prefs);

    await tester.pumpWidget(BiliApp(storage: storage));
    await tester.pumpAndSettle(const Duration(milliseconds: 600));

    // Wide desktop shows sidebar instead of BottomNavigationBar
    expect(find.text('Flutter Desktop'), findsOneWidget);
    expect(find.byType(BottomNavigationBar), findsNothing);

    // Open video detail -> split two-column view renders player & UP sidebar
    await tester.tap(find.byType(VideoGridCard).first);
    await tester.pumpAndSettle(const Duration(milliseconds: 500));
    expect(find.byIcon(Icons.fullscreen_rounded), findsOneWidget);
    expect(find.text('相关推荐'), findsOneWidget);
  });

  testWidgets('phone home fits enlarged text and keeps the banner aligned',
      (tester) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final storage = LocalStorage(await SharedPreferences.getInstance());
    await tester.pumpWidget(BiliApp(storage: storage));
    await tester.pumpAndSettle(const Duration(milliseconds: 350));
    final banner = find.byType(HomeBannerCarousel);
    final first = tester.getRect(find.byType(VideoGridCard).first);
    final second = tester.getRect(find.byType(VideoGridCard).at(1));
    expect(first.top, second.top);
    expect(first.left, tester.getRect(banner).left);
    expect(second.right, tester.getRect(banner).right);
    await tester.drag(banner, const Offset(-290, 0));
    await tester.pumpAndSettle();
    expect(find.text('2026 移动端跨端播放器内核深度横评'), findsOneWidget);
    await tester.tap(find.byTooltip('切换深色模式'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('切换浅色模式'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('wide home can load another page and resize to a short window',
      (tester) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final storage = LocalStorage(await SharedPreferences.getInstance());
    await tester.pumpWidget(BiliApp(storage: storage));
    await tester.pumpAndSettle(const Duration(milliseconds: 350));
    final cards = find.byType(VideoGridCard);
    final count = cards.evaluate().length;
    expect(tester.getSize(find.byType(HomeBannerCarousel)).width, 1440);
    await tester.tap(find.text('加载更多'));
    await tester.pumpAndSettle(const Duration(milliseconds: 350));
    expect(cards.evaluate().length, greaterThan(count));
    tester.view.physicalSize = const Size(840, 380);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('点击登录'));
    await tester.pumpAndSettle();
    expect(find.text('点击登录').hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('profile keeps account tools and favorites on a narrow screen',
      (tester) async {
    tester.view.physicalSize = const Size(320, 710);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.4;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final storage = LocalStorage(await SharedPreferences.getInstance());
    await storage.setBoardingPass('test_token');
    await storage.setUserName('Test');
    await tester.pumpWidget(BiliApp(storage: storage));
    const step = Duration(milliseconds: 400);
    await tester.pumpAndSettle(step);
    expect(find.byTooltip('通知中心'), findsNothing);
    await tester.tap(find.text('我的'));
    await tester.pumpAndSettle(step);
    expect(find.text('Test'), findsOneWidget);
    expect(find.text('粉丝'), findsOneWidget);
    expect(find.text('深色模式'), findsOneWidget);
    for (final name in ['职场进阶', '通知公告', '增值服务']) {
      expect(find.text(name), findsNothing);
    }
    await tester.tap(find.text('我的收藏'));
    await tester.pumpAndSettle(step);
    final stars = find.byTooltip('取消收藏');
    expect(stars, findsNWidgets(3));
    await tester.tap(stars.first);
    await tester.pumpAndSettle(step);
    expect(stars, findsNWidgets(2));
    await tester.tap(find.text('排行'));
    await tester.pumpAndSettle(step);
    await tester.tap(find.text('最新'));
    await tester.pumpAndSettle(step);
    await tester.tap(find.byType(VideoListCard).first);
    await tester.pumpAndSettle(step);
    expect(find.byIcon(Icons.fullscreen_rounded), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('auth handles validation, keyboard, focus and desktop resizing',
      (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final storage = LocalStorage(await SharedPreferences.getInstance());
    await tester.pumpWidget(BiliApp(storage: storage));
    await tester.pumpAndSettle(const Duration(milliseconds: 400));

    Future<void> press(Finder target) async {
      await tester.ensureVisible(target);
      await tester.pumpAndSettle();
      await tester.tap(target);
      await tester.pumpAndSettle(const Duration(milliseconds: 400));
    }

    await press(find.text('收藏'));
    await press(find.text('立即登录'));
    final fields = find.byType(TextField);
    expect(tester.widget<TextField>(fields.first).controller!.text, isEmpty);
    expect(tester.widget<TextField>(fields.last).controller!.text, isEmpty);
    await press(find.text('立即登录'));
    expect(
      tester.widget<TextField>(fields.first).decoration!.errorText,
      '请输入账号或手机号',
    );
    expect(
      tester.widget<TextField>(fields.last).decoration!.errorText,
      '请输入密码',
    );
    await tester.enterText(fields.first, 'viewer');
    await tester.pumpAndSettle();
    await press(find.byTooltip('清空账号'));
    expect(tester.widget<TextField>(fields.first).controller!.text, isEmpty);
    await tester.enterText(fields.first, 'viewer');
    await tester.enterText(fields.last, 'demo');
    tester.view.viewInsets = const FakeViewPadding(bottom: 275);
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<BiliMascotHeader>(find.byType(BiliMascotHeader))
          .protectPassword,
      isTrue,
    );
    expect(tester.widget<TextField>(fields.last).obscureText, isTrue);
    await press(find.byTooltip('显示密码'));
    expect(tester.widget<TextField>(fields.last).obscureText, isFalse);
    await press(find.byTooltip('隐藏密码'));
    tester.view.resetViewInsets();
    tester.view.physicalSize = const Size(1280, 800);
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(fields.first).controller!.text, 'viewer');
    expect(tester.getCenter(find.byType(BiliMascotHeader)).dx, lessThan(640));
    expect(tester.getCenter(fields.first).dx, greaterThan(640));
    await press(find.text('立即注册'));
    expect(fields, findsNWidgets(5));
    await press(find.text('立即注册'));
    expect(find.text('密码长度至少为 4 位'), findsOneWidget);
    await press(find.text('去登录'));
    expect(fields, findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });
}
