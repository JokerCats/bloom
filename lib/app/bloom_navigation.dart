import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

import 'bloom_theme.dart';

enum BloomTab {
  learning('学习', Icons.menu_book_outlined),
  review('复习', Icons.history),
  settings('设置', Icons.settings_outlined);

  const BloomTab(this.label, this.icon);
  final String label;
  final IconData icon;
}

class BloomBackground extends StatelessWidget {
  const BloomBackground({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(color: BloomColors.background),
    child: Stack(
      fit: StackFit.expand,
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(-0.9, -0.9),
              radius: 0.85,
              colors: [Color(0xFFDCE6FA), Color(0x00DCE6FA)],
            ),
          ),
        ),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(-0.8, 0.65),
              radius: 0.75,
              colors: [Color(0xFFEDE0F0), Color(0x00EDE0F0)],
            ),
          ),
        ),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(0.95, -0.3),
              radius: 0.65,
              colors: [Color(0xFFF8EAD9), Color(0x00F8EAD9)],
            ),
          ),
        ),
        child,
      ],
    ),
  );
}

class BloomNavigation extends StatelessWidget {
  const BloomNavigation({
    super.key,
    required this.wide,
    required this.selected,
    required this.onSelected,
  });

  final bool wide;
  final BloomTab selected;
  final ValueChanged<BloomTab> onSelected;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(wide ? 27 : 35);
    final items = [
      for (final tab in BloomTab.values)
        _NavigationItem(
          tab: tab,
          wide: wide,
          selected: selected == tab,
          onTap: () => onSelected(tab),
        ),
    ];
    final reduceTransparency = MediaQuery.of(context).highContrast;
    return Container(
      key: Key(wide ? 'side-navigation' : 'bottom-navigation'),
      width: wide ? 204 : null,
      margin: wide
          ? const EdgeInsets.fromLTRB(14, 14, 0, 14)
          : const EdgeInsets.fromLTRB(18, 0, 18, 10),
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: const [
          BoxShadow(color: Color(0x223C4D7C), blurRadius: 24, offset: Offset(0, 8)),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: reduceTransparency ? 0 : 16,
            sigmaY: reduceTransparency ? 0 : 16,
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: reduceTransparency ? BloomColors.surface : const Color(0xCFFFFFFF),
              borderRadius: radius,
              border: Border.all(color: Colors.white),
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: wide ? 12 : 6, vertical: wide ? 20 : 3),
              child: wide
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Padding(
                          padding: EdgeInsets.fromLTRB(12, 0, 0, 24),
                          child: Row(
                            children: [
                              Icon(Icons.eco_outlined, color: BloomColors.primary, size: 29),
                              SizedBox(width: 8),
                              Text(
                                'Bloom',
                                style: TextStyle(fontSize: 25, fontWeight: FontWeight.w700),
                              ),
                            ],
                          ),
                        ),
                        ...items,
                        const Spacer(),
                        const Padding(
                          padding: EdgeInsets.all(12),
                          child: Text(
                            '英语学习 · 个人课程\n示例数据',
                            style: TextStyle(
                              color: BloomColors.secondary,
                              fontSize: 12,
                              height: 1.5,
                            ),
                          ),
                        ),
                      ],
                    )
                  : Row(children: [for (final item in items) Expanded(child: item)]),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavigationItem extends StatelessWidget {
  const _NavigationItem({
    required this.tab,
    required this.wide,
    required this.selected,
    required this.onTap,
  });

  final BloomTab tab;
  final bool wide;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? BloomColors.navActive : BloomColors.navInactive;
    final label = Text(
      tab.label,
      style: TextStyle(
        color: color,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        fontSize: wide ? 15 : 12,
      ),
    );
    final icon = Icon(tab.icon, color: color, size: 23);
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 3),
      child: Semantics(
        selected: selected,
        button: true,
        child: Material(
          color: selected ? const Color(0xFFDDE7F8) : Colors.transparent,
          borderRadius: BorderRadius.circular(23),
          child: InkWell(
            key: Key('nav-${tab.name}'),
            onTap: onTap,
            borderRadius: BorderRadius.circular(23),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: wide ? 14 : 6, vertical: wide ? 11 : 4),
              child: wide
                  ? Row(children: [icon, const SizedBox(width: 12), label])
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [icon, const SizedBox(height: 1), label],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
