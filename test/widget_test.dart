import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:bloom/main.dart';
import 'package:bloom/app/bloom_theme.dart';
import 'package:bloom/features/learning/chapter.dart';
import 'package:bloom/features/learning/learning_page.dart';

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

Future<void> openJourney(
  WidgetTester tester,
  List<Chapter> chapters, {
  double textScale = 1,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(340, 640);
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    MaterialApp(
      theme: bloomTheme(),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: Scaffold(
        body: LearningPage(preferenceRecorded: false, chapters: chapters),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('不同长度课程的进度由数据计算；短课程显示全部章节', (tester) async {
    await openJourney(tester, const [
      Chapter('第一课', 'First lesson', ChapterState.completed, 8),
      Chapter('第二课', 'Second lesson', ChapterState.current, 8),
    ]);
    expect(find.text('已完成 1 / 2 · 50%'), findsOneWidget);
    expect(find.byKey(const Key('chapter-0')).hitTestable(), findsOneWidget);
    expect(find.byKey(const Key('chapter-1')).hitTestable(), findsOneWidget);
  });

  testWidgets('长课程初次打开能定位较后的当前章节', (tester) async {
    await openJourney(
      tester,
      List.generate(
        18,
        (i) => Chapter(
          '第 ${i + 1} 课',
          'Lesson ${i + 1}',
          i < 11
              ? ChapterState.completed
              : i == 11
              ? ChapterState.current
              : ChapterState.locked,
          8,
        ),
      ),
    );
    expect(find.text('已完成 11 / 18 · 61%'), findsOneWidget);
    expect(find.byKey(const Key('chapter-11')).hitTestable(), findsOneWidget);
    await tester.tap(find.byKey(const Key('continue-learning')));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byKey(const Key('chapter-preview')),
        matching: find.text('第 12 课'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('空课程不会除零或打开不存在的章节', (tester) async {
    await openJourney(tester, const []);
    expect(find.text('暂无课程'), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(find.byKey(const Key('continue-learning')))
          .onPressed,
      isNull,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('全部完成后保留复习节点但没有可继续的当前章节', (tester) async {
    await openJourney(tester, const [
      Chapter('第一课', 'First lesson', ChapterState.completed, 8),
    ]);
    expect(find.text('已完成 1 / 1 · 100%'), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(find.byKey(const Key('continue-learning')))
          .onPressed,
      isNull,
    );
    expect(find.byKey(const Key('chapter-0')).hitTestable(), findsOneWidget);
  });

  testWidgets('较长标题和两倍文字放大时路线保持可操作', (tester) async {
    await openJourney(tester, const [
      Chapter(
        '在陌生城市寻找火车站并询问如何到达目的地',
        'Ask for directions to a train station',
        ChapterState.current,
        12,
      ),
      Chapter('下一章节', 'Next lesson', ChapterState.locked, 8),
    ], textScale: 2);
    expect(find.byKey(const Key('chapter-0')).hitTestable(), findsOneWidget);
    expect(
      find.byKey(const Key('continue-learning')).hitTestable(),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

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
    expect(find.byKey(const Key('continue-learning')), findsOneWidget);
  });

  testWidgets('手机显示底部导航，可切换复习与设置并回到学习', (tester) async {
    await openApp(tester, const Size(375, 812));
    await preview(tester);
    expect(find.byKey(const Key('bottom-navigation')), findsOneWidget);
    expect(find.byKey(const Key('side-navigation')), findsNothing);
    expect(find.byKey(const Key('continue-learning')), findsOneWidget);
    expect(find.text('已完成 1 / 12 · 8%'), findsOneWidget);
    await tester.tap(find.byKey(const Key('nav-review')));
    await tester.pumpAndSettle();
    expect(find.text('巩固已学内容'), findsOneWidget);
    await tester.tap(find.byKey(const Key('nav-settings')));
    await tester.pumpAndSettle();
    expect(find.text('阿里云百炼'), findsOneWidget);
    await tester.tap(find.byKey(const Key('nav-learning')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('continue-learning')), findsOneWidget);
  });

  for (final width in [768.0, 1280.0]) {
    testWidgets('宽屏 $width 显示侧栏与相同学习入口', (tester) async {
      await openApp(tester, Size(width, 800));
      await preview(tester);
      expect(find.byKey(const Key('side-navigation')), findsOneWidget);
      expect(find.byKey(const Key('bottom-navigation')), findsNothing);
      expect(find.byKey(const Key('continue-learning')), findsOneWidget);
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

  for (final size in [
    const Size(340, 640),
    const Size(375, 812),
    const Size(768, 1024),
  ]) {
    testWidgets('地图 ${size.width}x${size.height} 的入口不被导航遮挡', (tester) async {
      await openApp(tester, size);
      await preview(tester);
      final button = find.byKey(const Key('continue-learning'));
      final map = find.byKey(const PageStorageKey('journey-map'));
      expect(button.hitTestable(), findsOneWidget);
      expect(find.byKey(const Key('chapter-1')).hitTestable(), findsOneWidget);
      expect(
        tester.getRect(button).top,
        greaterThanOrEqualTo(tester.getRect(map).bottom),
      );
      if (size.width < 720) {
        final navigation = find.byKey(const Key('bottom-navigation'));
        expect(
          tester.getRect(button).bottom,
          lessThanOrEqualTo(tester.getRect(navigation).top),
        );
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('向上探索完整路线，进度和继续入口不滚动', (tester) async {
    await openApp(tester, const Size(375, 812));
    await preview(tester);
    final map = find.byKey(const PageStorageKey('journey-map'));
    final first = find.byKey(const Key('chapter-0'));
    final current = find.byKey(const Key('chapter-1'));
    final last = find.byKey(const Key('chapter-11'));
    final button = find.byKey(const Key('continue-learning'));
    expect(find.text('已完成 1 / 12 · 8%'), findsOneWidget);
    expect(button.hitTestable(), findsOneWidget);
    final initialButton = tester.getRect(button);
    expect(first.hitTestable(), findsOneWidget);
    expect(current.hitTestable(), findsOneWidget);
    expect(
      tester.getCenter(first).dy,
      greaterThan(tester.getCenter(current).dy),
    );
    expect(find.byKey(const Key('chapter-4')).hitTestable(), findsOneWidget);
    expect(last.hitTestable(), findsNothing);
    await tester.drag(map, const Offset(0, 600));
    await tester.pumpAndSettle();
    await tester.drag(map, const Offset(0, 600));
    await tester.pumpAndSettle();
    expect(last.hitTestable(), findsOneWidget);
    expect(tester.getRect(button), initialButton);
    expect(find.text('已完成 1 / 12 · 8%'), findsOneWidget);
    final reached = tester.getCenter(last);
    await tester.tap(find.byKey(const Key('nav-review')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('nav-learning')));
    await tester.pumpAndSettle();
    expect(tester.getCenter(last), reached);
    expect(tester.takeException(), isNull);
  });

  testWidgets('当前与已完成章节可打开，锁定章节不可打开', (tester) async {
    await openApp(tester, const Size(375, 812));
    await preview(tester);
    await tester.tap(find.byKey(const Key('continue-learning')));
    await tester.pumpAndSettle();
    final dialog = find.byKey(const Key('chapter-preview'));
    expect(dialog, findsOneWidget);
    expect(
      find.descendant(of: dialog, matching: find.text('日常问候')),
      findsOneWidget,
    );
    await tester.tap(find.text('返回章节地图'));
    await tester.pumpAndSettle();
    final current = find.byKey(const Key('chapter-1'));
    await tester.tap(current);
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: dialog, matching: find.text('日常问候')),
      findsOneWidget,
    );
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
