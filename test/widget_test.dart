import 'package:bili_flutter/app.dart';
import 'package:bili_flutter/core/storage/local_storage.dart';
import 'package:bili_flutter/core/widgets/video_card.dart';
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
}
