import 'package:material_ui/material_ui.dart';

import '../../app/bloom_theme.dart';

typedef LearningPreferences = ({
  String level,
  String goal,
  String duration,
  String description,
});

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({
    super.key,
    required this.onPreview,
    required this.onSubmit,
    this.initial,
  });

  final VoidCallback onPreview;
  final ValueChanged<LearningPreferences> onSubmit;
  final LearningPreferences? initial;

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  String? level;
  String? goal;
  String? duration;
  late final TextEditingController description;

  @override
  void initState() {
    super.initState();
    level = widget.initial?.level;
    goal = widget.initial?.goal;
    duration = widget.initial?.duration;
    description = TextEditingController(text: widget.initial?.description);
  }

  @override
  void dispose() {
    description.dispose();
    super.dispose();
  }

  Widget _choices(
    String title,
    Map<String, String> choices,
    String? selected,
    ValueChanged<String> onSelected,
    String prefix,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final choice in choices.entries)
              ChoiceChip(
                key: Key('$prefix-${choice.key}'),
                label: Text(choice.value),
                selected: selected == choice.key,
                onSelected: (_) => setState(() => onSelected(choice.key)),
              ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final ready = level != null && goal != null && duration != null;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 12),
              const Row(
                children: [
                  Icon(Icons.eco_outlined, color: BloomColors.primary),
                  SizedBox(width: 8),
                  Text(
                    'Bloom',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                '定制你的英语课程',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              const Text(
                '告诉我们你想怎么学。此版本仅预览示例课程，不会调用 AI。',
                style: TextStyle(color: BloomColors.secondary),
              ),
              const SizedBox(height: 24),
              _choices(
                '英语水平',
                {'beginner': '初级', 'intermediate': '中级', 'advanced': '高级'},
                level,
                (v) => level = v,
                'level',
              ),
              const SizedBox(height: 22),
              _choices(
                '学习目标',
                {'daily': '日常交流', 'travel': '旅行', 'work': '职场'},
                goal,
                (v) => goal = v,
                'goal',
              ),
              const SizedBox(height: 22),
              _choices(
                '每日学习时长',
                {'5': '5 分钟', '15': '15 分钟', '30': '30 分钟'},
                duration,
                (v) => duration = v,
                'duration',
              ),
              const SizedBox(height: 22),
              Text(
                '还有什么想学的？（选填）',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              TextField(
                controller: description,
                maxLines: 3,
                decoration: const InputDecoration(
                  filled: true,
                  hintText: '例如：想学习旅行时的实用对话',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(16)),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              FilledButton(
                key: const Key('submit-profile'),
                onPressed: ready
                    ? () => widget.onSubmit((
                        level: level!,
                        goal: goal!,
                        duration: duration!,
                        description: description.text.trim(),
                      ))
                    : null,
                child: const Padding(
                  padding: EdgeInsets.all(8),
                  child: Text('确认学习偏好'),
                ),
              ),
              TextButton(
                key: const Key('preview-course'),
                onPressed: widget.onPreview,
                child: const Text('先体验示例课程'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
