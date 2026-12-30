import 'package:material_ui/material_ui.dart';

import '../../app/bloom_theme.dart';
import 'chapter.dart';

class LearningPage extends StatelessWidget {
  const LearningPage({super.key, required this.preferenceRecorded});

  final bool preferenceRecorded;

  void _openChapter(BuildContext context, Chapter chapter) {
    if (chapter.state == ChapterState.locked) return;
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        key: const Key('chapter-preview'),
        title: Text(chapter.title),
        content: Text(
          '示例课程 · ${chapter.subtitle}\n\n预计 ${chapter.minutes} 分钟。正式练习尚未接入。',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('返回章节地图'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final current = demoChapters.firstWhere(
      (c) => c.state == ChapterState.current,
    );
    final completed = demoChapters
        .where((c) => c.state == ChapterState.completed)
        .length;
    final progress = completed / demoChapters.length;
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        key: const PageStorageKey('learning-scroll'),
        padding: EdgeInsets.fromLTRB(
          constraints.maxWidth < 520 ? 20 : 32,
          24,
          constraints.maxWidth < 520 ? 20 : 32,
          112,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 860),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Header(wide: constraints.maxWidth >= 600),
                if (preferenceRecorded)
                  const Padding(
                    padding: EdgeInsets.only(top: 10),
                    child: Text(
                      '已记录本次学习偏好，当前仍为示例课程。',
                      style: TextStyle(color: BloomColors.secondary),
                    ),
                  ),
                const SizedBox(height: 18),
                _TodayCard(
                  chapter: current,
                  onTap: () => _openChapter(context, current),
                ),
                const SizedBox(height: 26),
                _MapHeader(
                  completed: completed,
                  total: demoChapters.length,
                  progress: progress,
                ),
                const SizedBox(height: 18),
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 495),
                    child: Column(
                      children: [
                        for (var i = 0; i < demoChapters.length; i++)
                          _ChapterRow(
                            index: i,
                            chapter: demoChapters[i],
                            last: i == demoChapters.length - 1,
                            onTap: () => _openChapter(context, demoChapters[i]),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.wide});
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final title = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'YOUR LEARNING PATH',
          style: TextStyle(
            color: BloomColors.secondary,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.4,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          '每天进步一点',
          style: Theme.of(context).textTheme.headlineMedium
              ?.copyWith(fontSize: wide ? 30 : 26),
        ),
        const Wrap(
          spacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              '英语 · A1 入门 · 第 1 单元',
              style: TextStyle(color: BloomColors.secondary, fontSize: 13),
            ),
            Text(
              '示例课程',
              style: TextStyle(
                color: BloomColors.navActive,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ],
    );
    final chip = Container(
      padding: EdgeInsets.symmetric(horizontal: wide ? 12 : 9, vertical: 8),
      decoration: BoxDecoration(
        color: BloomColors.navSurface,
        border: Border.all(color: BloomColors.outline),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.schedule, size: 17, color: BloomColors.secondary),
          const SizedBox(width: 5),
          Text(
            '每日 15 分钟',
            style: TextStyle(
              color: BloomColors.secondary,
              fontSize: wide ? 12 : 11,
            ),
          ),
        ],
      ),
    );
    return Row(
      crossAxisAlignment: wide
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        Expanded(child: title),
        const SizedBox(width: 10),
        chip,
      ],
    );
  }
}

class _TodayCard extends StatelessWidget {
  const _TodayCard({required this.chapter, required this.onTap});

  final Chapter chapter;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: BloomColors.surface,
      borderRadius: BorderRadius.circular(23),
      border: Border.all(color: BloomColors.outline),
      boxShadow: const [
        BoxShadow(
          color: BloomColors.shadow,
          blurRadius: 25,
          offset: Offset(0, 8),
        ),
      ],
    ),
    child: LayoutBuilder(
      builder: (context, constraints) {
        final info = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'TODAY · ${chapter.minutes} MIN',
              style: const TextStyle(
                color: BloomColors.secondary,
                fontSize: 11,
                letterSpacing: 1.1,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              chapter.title,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            Text(
              '${chapter.subtitle} · 从一句 Hello 开始。',
              style: const TextStyle(color: BloomColors.secondary),
            ),
          ],
        );
        final button = FilledButton(
          onPressed: onTap,
          style: FilledButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 21, vertical: 15),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('继续学习'),
              SizedBox(width: 8),
              Icon(Icons.arrow_forward, size: 19),
            ],
          ),
        );
        return constraints.maxWidth >= 480
            ? Row(
                children: [
                  Expanded(child: info),
                  const SizedBox(width: 16),
                  button,
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [info, const SizedBox(height: 14), button],
              );
      },
    ),
  );
}

class _MapHeader extends StatelessWidget {
  const _MapHeader({
    required this.completed,
    required this.total,
    required this.progress,
  });
  final int completed;
  final int total;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final name = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'UNIT 01 · FOUNDATIONS',
          style: TextStyle(
            color: BloomColors.secondary,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.1,
          ),
        ),
        Text('初次见面', style: Theme.of(context).textTheme.titleLarge),
      ],
    );
    final bar = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '已完成 $completed / $total · ${(progress * 100).round()}%',
          textAlign: TextAlign.right,
          style: const TextStyle(
            color: BloomColors.secondary,
            fontWeight: FontWeight.w600,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 6),
        LinearProgressIndicator(
          value: progress,
          minHeight: 7,
          borderRadius: BorderRadius.circular(8),
          backgroundColor: BloomColors.outline,
          color: BloomColors.primary,
          semanticsLabel: '单元进度',
        ),
      ],
    );
    return LayoutBuilder(
      builder: (context, constraints) => Row(
        children: [
          Expanded(child: name),
          const SizedBox(width: 8),
          SizedBox(
            width: constraints.maxWidth >= 465
                ? 190
                : constraints.maxWidth * 0.40,
            child: bar,
          ),
        ],
      ),
    );
  }
}

class _ChapterRow extends StatelessWidget {
  const _ChapterRow({
    required this.index,
    required this.chapter,
    required this.last,
    required this.onTap,
  });
  final int index;
  final Chapter chapter;
  final bool last;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (fill, border, icon, foreground) = switch (chapter.state) {
      ChapterState.completed => (
        BloomColors.navSelectedSurface,
        BloomColors.completed,
        Icons.check,
        BloomColors.completed,
      ),
      ChapterState.current => (
        BloomColors.current,
        BloomColors.current,
        Icons.play_arrow,
        Colors.white,
      ),
      ChapterState.locked => (
        BloomColors.surface,
        BloomColors.lockedBorder,
        Icons.lock_outline,
        BloomColors.secondary,
      ),
    };
    const offsets = [20.0, 36.0, 12.0, 28.0];
    final offset = offsets[index % offsets.length];
    return Stack(
      children: [
        if (!last)
          Positioned.fill(
            child: CustomPaint(
              painter: _DashedConnection(
                startX: offset + 32,
                endX: offsets[(index + 1) % offsets.length] + 32,
              ),
            ),
          ),
        Padding(
          padding: EdgeInsets.only(left: offset, bottom: 22),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                label: '${chapter.title}，${chapter.state.label}',
                button: true,
                enabled: chapter.state != ChapterState.locked,
                child: Material(
                  color: fill,
                  shape: CircleBorder(
                    side: BorderSide(color: border, width: 2),
                  ),
                  child: InkWell(
                    key: Key('chapter-$index'),
                    customBorder: const CircleBorder(),
                    onTap: chapter.state == ChapterState.locked ? null : onTap,
                    child: SizedBox(
                      width: 64,
                      height: 64,
                      child: Icon(icon, size: 28, color: foreground),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      chapter.title,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      chapter.subtitle,
                      style: const TextStyle(
                        color: BloomColors.secondary,
                        fontSize: 13,
                      ),
                    ),
                    Text(
                      chapter.state.label,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: switch (chapter.state) {
                          ChapterState.completed => BloomColors.completed,
                          ChapterState.current => BloomColors.current,
                          ChapterState.locked => BloomColors.secondary,
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DashedConnection extends CustomPainter {
  const _DashedConnection({required this.startX, required this.endX});

  final double startX;
  final double endX;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(startX, 32)
      ..lineTo(endX, size.height);
    final paint = Paint()
      ..color = BloomColors.connection
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    for (final metric in path.computeMetrics()) {
      for (double distance = 0; distance < metric.length; distance += 10) {
        final end = (distance + 5).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, end), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedConnection oldDelegate) =>
      startX != oldDelegate.startX || endX != oldDelegate.endX;
}
