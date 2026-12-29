import 'package:material_ui/material_ui.dart';

import '../features/learning/learning_page.dart';
import '../features/onboarding/onboarding_page.dart';
import '../features/review/review_page.dart';
import '../features/settings/settings_page.dart';
import 'bloom_navigation.dart';
import 'bloom_theme.dart';

class BloomApp extends StatelessWidget {
  const BloomApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Bloom',
    theme: bloomTheme(),
    debugShowCheckedModeBanner: false,
    home: const _BloomShell(),
  );
}

class _BloomShell extends StatefulWidget {
  const _BloomShell();

  @override
  State<_BloomShell> createState() => _BloomShellState();
}

class _BloomShellState extends State<_BloomShell> {
  BloomTab _tab = BloomTab.learning;
  bool _showOnboarding = true;
  LearningPreferences? _preferences;

  void _enterDemo([LearningPreferences? preferences]) {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _preferences = preferences ?? _preferences;
      _showOnboarding = false;
      _tab = BloomTab.learning;
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: BloomBackground(
      child: SafeArea(
        child: _showOnboarding
            ? OnboardingPage(
                initial: _preferences,
                onPreview: _enterDemo,
                onSubmit: _enterDemo,
              )
            : LayoutBuilder(
                builder: (context, constraints) {
                  final wide = constraints.maxWidth >= 720;
                  final page = IndexedStack(
                    index: _tab.index,
                    children: [
                      LearningPage(preferenceRecorded: _preferences != null),
                      const ReviewPage(),
                      SettingsPage(
                        onEditPreferences: () =>
                            setState(() => _showOnboarding = true),
                      ),
                    ],
                  );
                  final navigation = BloomNavigation(
                    wide: wide,
                    selected: _tab,
                    onSelected: (tab) => setState(() => _tab = tab),
                  );
                  return wide
                      ? Row(
                          children: [
                            navigation,
                            Expanded(child: page),
                          ],
                        )
                      : Stack(
                          fit: StackFit.expand,
                          children: [
                            page,
                            Align(
                              alignment: Alignment.bottomCenter,
                              child: navigation,
                            ),
                          ],
                        );
                },
              ),
      ),
    ),
  );
}
