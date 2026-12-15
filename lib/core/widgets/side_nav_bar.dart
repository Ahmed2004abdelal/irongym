import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class SideNavBar extends StatelessWidget {
  const SideNavBar({
    super.key,
    required this.selectedIndex,
    required this.onSelected,
    required this.onBackup,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final VoidCallback onBackup;

  static const _items = [
    (icon: Icons.contactless_outlined, label: 'مسح الكارت'),
    (icon: Icons.people_outline, label: 'المشتركين'),
    (icon: Icons.bar_chart, label: 'التقارير'),
  ];

  @override
  Widget build(BuildContext context) {
    // في النافذة الصغيرة نعرض الأيقونات بس
    final compact = MediaQuery.sizeOf(context).width < 1000;

    return Container(
      width: compact ? 80 : 220,
      color: AppColors.surface,
      padding: EdgeInsets.all(compact ? 12 : 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.fitness_center, color: AppColors.accent),
                if (!compact) ...const [
                  SizedBox(width: 8),
                  Text(
                    'IRON GYM',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          for (final (index, item) in _items.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _NavItem(
                icon: item.icon,
                label: item.label,
                compact: compact,
                selected: index == selectedIndex,
                onTap: () => onSelected(index),
              ),
            ),
          const Spacer(),
          _NavItem(
            icon: Icons.save_alt,
            label: 'نسخة احتياطية',
            compact: compact,
            selected: false,
            onTap: onBackup,
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.compact,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool compact;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.background : AppColors.muted;

    return Material(
      color: selected ? AppColors.accent : Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: compact
              ? Tooltip(
                  message: label,
                  child: Icon(icon, color: color),
                )
              : Row(
                  children: [
                    Icon(icon, color: color),
                    const SizedBox(width: 12),
                    Text(
                      label,
                      style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
