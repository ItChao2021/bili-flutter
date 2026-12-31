import 'package:bili_flutter/app.dart';
import 'package:bili_flutter/core/storage/local_storage.dart';
import 'package:bili_flutter/core/widgets/video_card.dart';
import 'package:bili_flutter/features/video_detail/widgets/bili_video_player.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> launch(WidgetTester tester, {bool signedIn = false}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({});
  final storage = LocalStorage(await SharedPreferences.getInstance());
  if (signedIn) {
    await storage.setUserName('viewer');
    await storage.setBoardingPass('test');
  }
  await tester.pumpWidget(BiliApp(storage: storage));
  await tester.pumpAndSettle(const Duration(milliseconds: 400));
}

Future<void> press(WidgetTester tester, Finder target) async {
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle(const Duration(milliseconds: 400));
}

void main() {
  testWidgets('search filters cached videos, opens a result and preserves home',
      (tester) async {
    await launch(tester);
    await press(tester, find.text('搜索视频'));
    final input = find.byType(TextField);
    await tester.enterText(input, 'NoSuchVideo');
    await tester.pump();
    expect(find.textContaining('没有匹配'), findsOneWidget);
    await tester.enterText(input, '极客 mediakit');
    await tester.pump();
    expect(find.byType(VideoListCard), findsOneWidget);
    await press(tester, find.byType(VideoListCard));
    expect(find.byType(BiliVideoPlayer), findsOneWidget);
    await press(tester, find.text('返回'));
    expect(find.text('搜索视频'), findsOneWidget);
  });

  testWidgets(
      'controls hide during playback; keyboard, speed and fullscreen work',
      (tester) async {
    await launch(tester);
    await press(tester, find.byType(VideoGridCard).first);
    expect(find.text('封面预览'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byIcon(Icons.pause_rounded).hitTestable(), findsNothing);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pumpAndSettle();
    expect(find.byTooltip('播放视频'), findsOneWidget);
    final slider = find.byType(Slider);
    final before = tester.widget<Slider>(slider).value;
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();
    expect(tester.widget<Slider>(slider).value, greaterThan(before));
    await press(tester, find.text('倍速 1×'));
    await press(
      tester,
      find.ancestor(
        of: find.text('1.5×'),
        matching: find.byType(CheckedPopupMenuItem<double>),
      ),
    );
    expect(find.text('倍速 1.5×'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyF);
    await tester.pumpAndSettle();
    expect(find.text('退出全屏'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('退出全屏'), findsNothing);
    expect(find.text('倍速 1.5×'), findsOneWidget);
  });

  testWidgets('favorite resumes after sign in; help never toggles consent',
      (tester) async {
    await launch(tester);
    await press(tester, find.byType(VideoGridCard).at(2));
    await press(tester, find.byTooltip('收藏'));
    await press(tester, find.text('隐私说明'));
    await press(tester, find.text('知道了'));
    expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isFalse);
    final fields = find.byType(TextField);
    await tester.enterText(fields.first, 'viewer');
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(fields.last).focusNode!.hasFocus, isTrue);
    await tester.enterText(fields.last, 'example');
    await press(tester, find.text('立即登录'));
    expect(find.textContaining('请先阅读'), findsOneWidget);
    await press(tester, find.byType(Checkbox));
    await press(tester, find.text('立即登录'));
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    expect(find.byTooltip('取消收藏'), findsOneWidget);
  });

  testWidgets('favorites support undo, logout requires confirmation',
      (tester) async {
    await launch(tester, signedIn: true);
    await press(tester, find.text('收藏'));
    final stars = find.byTooltip('取消收藏');
    await press(tester, stars.first);
    expect(stars, findsNWidgets(2));
    await press(tester, find.text('撤销'));
    expect(stars, findsNWidgets(3));
    await press(tester, find.text('我的'));
    expect(find.text('新账号注册'), findsNothing);
    await press(tester, find.text('退出登录'));
    await press(tester, find.text('取消'));
    expect(find.text('viewer'), findsOneWidget);
    await press(tester, find.text('退出登录'));
    await press(tester, find.text('确认退出'));
    expect(find.text('新账号注册'), findsOneWidget);
    expect(find.text('viewer'), findsNothing);
  });
}
