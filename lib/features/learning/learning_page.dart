import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../app/bloom_theme.dart';
import 'chapter.dart';

class LearningPage extends StatefulWidget {
  const LearningPage({
    super.key,
    required this.preferenceRecorded,
    this.chapters = demoChapters,
  });

  final bool preferenceRecorded;
  final List<Chapter> chapters;

  @override
  State<LearningPage> createState() => _LearningPageState();
}

class _LearningPageState extends State<LearningPage> {
  final _scrollController = ScrollController();
  bool _positioned = false;

  int get _currentIndex => widget.chapters.indexWhere(
    (chapter) => chapter.state == ChapterState.current,
  );

  @override
  void didUpdateWidget(covariant LearningPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldIndex = oldWidget.chapters.indexWhere(
      (chapter) => chapter.state == ChapterState.current,
    );
    if (oldIndex != _currentIndex) _positioned = false;
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _openChapter(Chapter chapter) {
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

  // Focus the current lesson when a course first opens, not on every rebuild.
  void _positionCurrent(int index, double rowHeight, double viewportHeight) {
    if (_positioned || index < 0) return;
    _positioned = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      final target = (index + 0.5) * rowHeight - viewportHeight / 2;
      _scrollController.jumpTo(
        target.clamp(0.0, _scrollController.position.maxScrollExtent),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final chapters = widget.chapters;
    final completed = chapters
        .where((chapter) => chapter.state == ChapterState.completed)
        .length;
    final currentIndex = _currentIndex;
    final current = currentIndex < 0 ? null : chapters[currentIndex];

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _JourneyHeader(
              completed: completed,
              total: chapters.length,
              preferenceRecorded: widget.preferenceRecorded,
            ),
            Expanded(
              child: chapters.isEmpty
                  ? const Center(child: Text('暂无课程'))
                  : LayoutBuilder(
                      builder: (context, constraints) {
                        final rowHeight = math.max(
                          96.0,
                          MediaQuery.textScalerOf(context).scale(16) * 3 + 38,
                        );
                        _positionCurrent(
                          currentIndex,
                          rowHeight,
                          constraints.maxHeight,
                        );
                        return ListView.builder(
                          key: const PageStorageKey('journey-map'),
                          controller: _scrollController,
                          reverse: true,
                          padding: EdgeInsets.zero,
                          itemExtent: rowHeight,
                          itemCount: chapters.length + 1,
                          itemBuilder: (context, index) {
                            if (index == chapters.length) {
                              return const Center(
                                child: Text(
                                  '旅程终点',
                                  style: TextStyle(
                                    color: BloomColors.primary,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              );
                            }
                            return _JourneyRow(
                              index: index,
                              chapter: chapters[index],
                              last: index == chapters.length - 1,
                              onTap: () => _openChapter(chapters[index]),
                            );
                          },
                        );
                      },
                    ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 6, 20, 8),
              child: FilledButton(
                key: const Key('continue-learning'),
                onPressed: current == null ? null : () => _openChapter(current),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                ),
                child: Text(
                  current != null
                      ? '继续学习 · ${current.title} →'
                      : completed == chapters.length && chapters.isNotEmpty
                      ? '课程已完成'
                      : '暂无可继续的课程',
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _JourneyHeader extends StatelessWidget {
  const _JourneyHeader({
    required this.completed,
    required this.total,
    required this.preferenceRecorded,
  });

  final int completed;
  final int total;
  final bool preferenceRecorded;

  @override
  Widget build(BuildContext context) {
    final progress = total == 0 ? 0.0 : completed / total;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 4,
            children: [
              const Text(
                '英语 · A1 入门',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
              ),
              Text(
                '已完成 $completed / $total · ${(progress * 100).round()}%',
                style: const TextStyle(
                  color: BloomColors.secondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          LinearProgressIndicator(
            value: progress,
            minHeight: 5,
            borderRadius: BorderRadius.circular(5),
            backgroundColor: BloomColors.outline,
            color: BloomColors.primary,
            semanticsLabel: '课程进度',
          ),
          const SizedBox(height: 5),
          const Text(
            '示例课程',
            style: TextStyle(color: BloomColors.secondary, fontSize: 11),
          ),
          if (preferenceRecorded)
            const Text(
              '已记录学习偏好，当前展示示例课程。',
              style: TextStyle(color: BloomColors.secondary, fontSize: 12),
            ),
        ],
      ),
    );
  }
}

// Each row knows only its own chapter and its two neighbors' path positions.
class _JourneyRow extends StatelessWidget {
  const _JourneyRow({
    required this.index,
    required this.chapter,
    required this.last,
    required this.onTap,
  });

  final int index;
  final Chapter chapter;
  final bool last;
  final VoidCallback onTap;

  static const _positions = [-0.55, 0.35, 0.70, -0.35, 0.55, -0.65];
  static double _position(int index) => _positions[index % _positions.length];

  @override
  Widget build(BuildContext context) {
    final isCurrent = chapter.state == ChapterState.current;
    final unlocked = chapter.state != ChapterState.locked;
    final icon = switch (chapter.state) {
      ChapterState.completed => Icons.check_circle,
      ChapterState.current => Icons.play_circle_fill,
      ChapterState.locked => Icons.lock_outline,
    };
    final iconColor = switch (chapter.state) {
      ChapterState.completed => BloomColors.completed,
      ChapterState.current => Colors.white,
      ChapterState.locked => BloomColors.secondary,
    };
    final number = (index + 1).toString().padLeft(2, '0');

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final pillWidth = math.min(230.0, width * 0.74);
        double centerX(int i) =>
            width / 2 + (width - pillWidth) * _position(i) / 2;
        final center = centerX(index);

        return Stack(
          fit: StackFit.expand,
          children: [
            CustomPaint(
              painter: _JourneyPath(
                centerX: center,
                topX: last ? width / 2 : (center + centerX(index + 1)) / 2,
                bottomX: index == 0
                    ? center
                    : (center + centerX(index - 1)) / 2,
                first: index == 0,
              ),
            ),
            Align(
              alignment: Alignment(_position(index), 0),
              child: SizedBox(
                width: pillWidth,
                child: Semantics(
                  label: '$number ${chapter.title}，${chapter.state.label}',
                  button: true,
                  enabled: unlocked,
                  child: Material(
                    color: isCurrent
                        ? BloomColors.current
                        : BloomColors.surface,
                    elevation: 1,
                    shadowColor: BloomColors.shadow,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28),
                      side: BorderSide(
                        color: isCurrent
                            ? BloomColors.current
                            : BloomColors.lockedBorder,
                      ),
                    ),
                    child: InkWell(
                      key: Key('chapter-$index'),
                      onTap: unlocked ? onTap : null,
                      borderRadius: BorderRadius.circular(28),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 48),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          child: Row(
                            children: [
                              Icon(icon, color: iconColor, size: 23),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  '$number ${chapter.title}',
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: isCurrent
                                        ? Colors.white
                                        : BloomColors.text,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _JourneyPath extends CustomPainter {
  const _JourneyPath({
    required this.centerX,
    required this.topX,
    required this.bottomX,
    required this.first,
  });

  final double centerX;
  final double topX;
  final double bottomX;
  final bool first;

  @override
  void paint(Canvas canvas, Size size) {
    final middle = size.height / 2;
    final path = Path();
    if (first) {
      path.moveTo(centerX, middle);
    } else {
      path
        ..moveTo(bottomX, size.height)
        ..cubicTo(
          bottomX,
          middle * 1.5,
          centerX,
          middle * 1.5,
          centerX,
          middle,
        );
    }
    path.cubicTo(centerX, middle * 0.5, topX, middle * 0.5, topX, 0);

    final road = Paint()
      ..color = BloomColors.surface
      ..style = PaintingStyle.stroke
      ..strokeWidth = 22
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(path, road);

    final line = Paint()
      ..color = BloomColors.connection
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;

    for (final metric in path.computeMetrics()) {
      for (double distance = 0; distance < metric.length; distance += 9) {
        canvas.drawPath(
          metric.extractPath(distance, math.min(distance + 4, metric.length)),
          line,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_JourneyPath oldDelegate) =>
      centerX != oldDelegate.centerX ||
      topX != oldDelegate.topX ||
      bottomX != oldDelegate.bottomX ||
      first != oldDelegate.first;
}
