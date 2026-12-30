import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:bloom/main.dart';

Future<void> openApp(WidgetTester tester, Size size) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(const MyApp());
  await tester.pumpAndSettle();
}

Future<void> preview(WidgetTester tester) async {
  final button = find.byKey(const Key('preview-course'));
  await tester.ensureVisible(button);
  await tester.tap(button);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('English Journey 使用暖纸白页面与森林绿主操作', (tester) async {
    await openApp(tester, const Size(375, 812));
    final theme = Theme.of(tester.element(find.byType(Scaffold)));
    expect(theme.scaffoldBackgroundColor, const Color(0xFFF8F2E6));
    expect(theme.colorScheme.primary, const Color(0xFF244B36));
  });

  testWidgets('学习导航选中时使用森林绿，切换仍可用', (tester) async {
    await openApp(tester, const Size(375, 812));
    await preview(tester);
    final learning = find.byKey(const Key('nav-learning'));
    final review = find.byKey(const Key('nav-review'));
    Color? iconColor(Finder item) => tester
        .widget<Icon>(find.descendant(of: item, matching: find.byType(Icon)))
        .color;
    expect(iconColor(learning), const Color(0xFF244B36));
    expect(iconColor(review), isNot(const Color(0xFF244B36)));
    await tester.tap(review);
    await tester.pumpAndSettle();
    expect(iconColor(review), const Color(0xFF244B36));
    expect(iconColor(learning), isNot(const Color(0xFF244B36)));
  });

  testWidgets('当前章为砖红，已完成章为绿色且锁定章不可点击', (tester) async {
    await openApp(tester, const Size(375, 812));
    await preview(tester);
    final current = find.byKey(const Key('chapter-1'));
    final circle = find
        .ancestor(of: current, matching: find.byType(Material))
        .first;
    expect(tester.widget<Material>(circle).color, const Color(0xFFAD4934));
    final completed = find.byKey(const Key('chapter-0'));
    expect(tester.widget<InkWell>(completed).onTap, isNotNull);
    final locked = find.byKey(const Key('chapter-2'));
    expect(tester.widget<InkWell>(locked).onTap, isNull);
  });

  testWidgets('首次进入问卷，未选择完整偏好时不能提交', (tester) async {
    await openApp(tester, const Size(375, 812));
    expect(find.text('定制你的英语课程'), findsOneWidget);
    final submit = find.byKey(const Key('submit-profile'));
    expect(tester.widget<FilledButton>(submit).onPressed, isNull);
    for (final key in ['level-beginner', 'goal-daily', 'duration-15']) {
      final chip = find.byKey(Key(key));
      await tester.ensureVisible(chip);
      await tester.tap(chip);
      await tester.pumpAndSettle();
    }
    expect(tester.widget<FilledButton>(submit).onPressed, isNotNull);
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(find.text('示例课程'), findsWidgets);
    expect(find.text('继续学习'), findsOneWidget);
  });

  testWidgets('手机显示底部导航，可切换复习与设置并回到学习', (tester) async {
    await openApp(tester, const Size(375, 812));
    await preview(tester);
    expect(find.byKey(const Key('bottom-navigation')), findsOneWidget);
    expect(find.byKey(const Key('side-navigation')), findsNothing);
    expect(find.text('继续学习'), findsOneWidget);
    expect(find.text('已完成 1 / 4 · 25%'), findsOneWidget);
    await tester.tap(find.byKey(const Key('nav-review')));
    await tester.pumpAndSettle();
    expect(find.text('巩固已学内容'), findsOneWidget);
    await tester.tap(find.byKey(const Key('nav-settings')));
    await tester.pumpAndSettle();
    expect(find.text('阿里云百炼'), findsOneWidget);
    await tester.tap(find.byKey(const Key('nav-learning')));
    await tester.pumpAndSettle();
    expect(find.text('继续学习'), findsOneWidget);
  });

  for (final width in [768.0, 1280.0]) {
    testWidgets('宽屏 $width 显示侧栏与相同学习入口', (tester) async {
      await openApp(tester, Size(width, 800));
      await preview(tester);
      expect(find.byKey(const Key('side-navigation')), findsOneWidget);
      expect(find.byKey(const Key('bottom-navigation')), findsNothing);
      expect(find.text('继续学习'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('手机导航紧凑且每项保留可触摸高度', (tester) async {
    await openApp(tester, const Size(375, 812));
    await preview(tester);
    final nav = find.byKey(const Key('bottom-navigation'));
    final item = find.byKey(const Key('nav-learning'));
    // Compact shape accepted in visual review (71 logical px including margin).
    expect(tester.getSize(nav).height, lessThanOrEqualTo(72));
    expect(tester.getSize(item).height, greaterThanOrEqualTo(44));
  });

  for (final width in [320.0, 375.0]) {
    testWidgets('手机 $width 每日时长保持标题区右上角', (tester) async {
      await openApp(tester, Size(width, 812));
      await preview(tester);
      final header = tester.getTopLeft(find.text('YOUR LEARNING PATH'));
      final duration = tester.getTopLeft(find.text('每日 15 分钟'));
      expect(duration.dx, greaterThan(header.dx + 100));
      expect(duration.dy - header.dy, lessThan(32));
      expect(tester.takeException(), isNull);
    });
  }

  for (final width in [320.0, 375.0]) {
    testWidgets('手机 $width 学习按钮铺满卡片内容', (tester) async {
      await openApp(tester, Size(width, 812));
      await preview(tester);
      final button = find.ancestor(
        of: find.text('继续学习'),
        matching: find.byType(FilledButton),
      );
      expect(tester.getSize(button).width, greaterThanOrEqualTo(width - 84));
    });

    testWidgets('手机 $width 单元进度与标题并排', (tester) async {
      await openApp(tester, Size(width, 812));
      await preview(tester);
      final title = tester.getRect(find.text('初次见面'));
      final progress = tester.getRect(find.text('已完成 1 / 4 · 25%'));
      expect(progress.left, greaterThan(title.right));
      expect((progress.center.dy - title.center.dy).abs(), lessThan(35));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('当前与已完成章节可打开，锁定章节不可打开', (tester) async {
    await openApp(tester, const Size(375, 812));
    await preview(tester);
    await tester.tap(find.text('继续学习'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('chapter-preview')), findsOneWidget);
    await tester.tap(find.text('返回章节地图'));
    await tester.pumpAndSettle();
    final done = find.byKey(const Key('chapter-0'));
    await tester.ensureVisible(done);
    await tester.tap(done);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('chapter-preview')), findsOneWidget);
    await tester.tap(find.text('返回章节地图'));
    await tester.pumpAndSettle();
    final locked = find.byKey(const Key('chapter-2'));
    await tester.ensureVisible(locked);
    await tester.tap(locked);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('chapter-preview')), findsNothing);
  });

  testWidgets('窄屏可滚动，设置可以重新进入问卷', (tester) async {
    await openApp(tester, const Size(320, 568));
    await preview(tester);
    expect(tester.takeException(), isNull);
    await tester.tap(find.byKey(const Key('nav-settings')));
    await tester.pumpAndSettle();
    final edit = find.text('重新填写学习问卷');
    await tester.ensureVisible(edit);
    await tester.tap(edit);
    await tester.pumpAndSettle();
    expect(find.text('定制你的英语课程'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
