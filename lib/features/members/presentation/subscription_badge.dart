import 'package:material_ui/material_ui.dart';

import '../../../core/database/database.dart';
import '../../../core/theme/app_theme.dart';

class SubscriptionBadge extends StatelessWidget {
  const SubscriptionBadge(this.state, {super.key});

  final SubscriptionState state;

  @override
  Widget build(BuildContext context) {
    final (color, label) = switch (state) {
      SubscriptionState.active => (AppColors.success, 'فعال'),
      SubscriptionState.upcoming => (AppColors.warning, 'لسه مبدأش'),
      SubscriptionState.expired => (AppColors.danger, 'المدة انتهت'),
      SubscriptionState.sessionsFinished => (AppColors.danger, 'الحصص خلصت'),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        border: Border.all(color: color),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(label, style: TextStyle(color: color)),
    );
  }
}
