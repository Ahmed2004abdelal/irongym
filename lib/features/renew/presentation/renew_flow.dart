import 'package:material_ui/material_ui.dart';

import '../../../core/database/database.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import 'subscription_dialog.dart';

/// يعرض إن الاشتراك خلص، ولو داس "تجديد" يفتح dialog التجديد.
/// بيرجع true لو اتحفظ اشتراك جديد.
Future<bool> showExpiredAndRenew(
  BuildContext context,
  AppDatabase database,
  Member member,
  Subscription? subscription,
) async {
  final renew = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (context) => AlertDialog(
      icon: const Icon(Icons.cancel, color: AppColors.danger, size: 56),
      title: const Text('الاشتراك خلص'),
      content: Text(
        '${member.name}\n${_reason(subscription)}',
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 18),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('إلغاء'),
        ),
        FilledButton(
          autofocus: true,
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('تجديد'),
        ),
      ],
    ),
  );
  if (renew != true || !context.mounted) return false;

  final saved = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) => SubscriptionDialog(
      database: database,
      cardUid: member.cardUid,
      member: member,
    ),
  );
  return saved ?? false;
}

String _reason(Subscription? s) {
  if (s == null) return 'مفيش اشتراك متسجل';
  if (s.remainingSessions <= 0) return 'الحصص خلصت';
  return 'المدة انتهت يوم ${formatDate(s.endDate)}'
      ' وكان فاضل ${s.remainingSessions} حصة';
}
