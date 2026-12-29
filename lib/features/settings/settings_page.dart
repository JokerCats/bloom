import 'package:material_ui/material_ui.dart';

import '../../app/bloom_theme.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key, required this.onEditPreferences});
  final VoidCallback onEditPreferences;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.fromLTRB(24, 32, 24, 110),
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('设置', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 20),
            Card(
              color: BloomColors.surface,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'AI 提供商',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      '阿里云百炼',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      '暂未接入 API。',
                      style: TextStyle(color: BloomColors.secondary),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            OutlinedButton(
              onPressed: onEditPreferences,
              child: const Text('重新填写学习问卷'),
            ),
          ],
        ),
      ),
    ),
  );
}
