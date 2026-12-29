import 'package:material_ui/material_ui.dart';

import '../../app/bloom_theme.dart';

class ReviewPage extends StatelessWidget {
  const ReviewPage({super.key});

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.history, size: 48, color: BloomColors.primary),
          const SizedBox(height: 16),
          Text('巩固已学内容', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          const Text(
            '错题与已学单词将在后续版本提供。',
            textAlign: TextAlign.center,
            style: TextStyle(color: BloomColors.secondary),
          ),
        ],
      ),
    ),
  );
}
