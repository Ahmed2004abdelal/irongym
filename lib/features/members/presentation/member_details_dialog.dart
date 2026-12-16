import 'package:flutter/material.dart';

import '../../../core/database/database.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../renew/presentation/renew_flow.dart';
import '../../renew/presentation/subscription_dialog.dart';
import 'edit_member_dialog.dart';
import 'subscription_badge.dart';

/// بيانات العضو وباقاته وحضوره، ومنها تسجيل حضور وتجديد وتعديل
class MemberDetailsDialog extends StatefulWidget {
  const MemberDetailsDialog({
    super.key,
    required this.database,
    required this.member,
  });

  final AppDatabase database;
  final Member member;

  @override
  State<MemberDetailsDialog> createState() => _MemberDetailsDialogState();
}

class _MemberDetailsDialogState extends State<MemberDetailsDialog> {
  late Member _member = widget.member;
  List<Subscription> _subscriptions = [];
  List<AttendanceRecord> _attendance = [];
  String? _message;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final subscriptions = await widget.database.subscriptionsOf(_member.id);
    final attendance = await widget.database.attendanceOf(_member.id);
    if (!mounted) return;
    setState(() {
      _subscriptions = subscriptions;
      _attendance = attendance;
    });
  }

  /// بيمنع تنفيذ عمليتين مع بعض لو الزرار اتداس مرتين
  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
      await _load();
    } catch (error) {
      debugPrint('member action failed: $error');
      if (mounted) setState(() => _message = 'حصلت مشكلة، جرّب تاني');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _checkIn() async {
    final result = await widget.database.scanCard(_member.cardUid);
    if (!mounted) return;

    setState(() {
      _message = switch (result.status) {
        ScanStatus.checkedIn => 'تم تسجيل الحضور وخصم حصة',
        ScanStatus.alreadyCheckedIn => 'اتسجل من لحظات، مفيش خصم',
        ScanStatus.notStarted => 'الاشتراك لسه مبدأش',
        ScanStatus.needsRenewal => 'الاشتراك خلص',
        ScanStatus.newCard => 'الكارت مش متسجل',
      };
    });
    if (result.status == ScanStatus.needsRenewal) {
      final saved = await showExpiredAndRenew(
        context,
        widget.database,
        _member,
        result.subscription,
      );
      if (saved && mounted) setState(() => _message = 'اتجدد الاشتراك');
    }
  }

  Future<void> _renew() async {
    final saved = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => SubscriptionDialog(
        database: widget.database,
        cardUid: _member.cardUid,
        member: _member,
      ),
    );
    if (saved != true) return;
    final updated = await widget.database.findByCard(_member.cardUid);
    if (mounted && updated != null) {
      setState(() {
        _member = updated;
        _message = 'اتجدد الاشتراك';
      });
    }
  }

  Future<void> _edit() async {
    final updated = await showDialog<Member>(
      context: context,
      barrierDismissible: false,
      builder: (_) =>
          EditMemberDialog(database: widget.database, member: _member),
    );
    if (updated != null && mounted) setState(() => _member = updated);
  }

  Future<void> _delete() async {
    if (_busy) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('حذف عضو'),
        content: Text(
          'متأكد إنك عايز تحذف ${_member.name}؟\n'
          'مفيش رجوع، وإيراداته هتفضل في التقارير.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;

    setState(() => _busy = true);
    try {
      await widget.database.deleteMember(_member.id);
      if (mounted) Navigator.of(context).pop();
    } catch (error) {
      debugPrint('delete failed: $error');
      if (!mounted) return;
      setState(() {
        _busy = false;
        _message = 'الحذف فشل، جرّب تاني';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final today = dayOnly(DateTime.now());

    return AlertDialog(
      title: Text(_member.name),
      content: SizedBox(
        width: 520,
        height: 480,
        child: ListView(
          children: [
            Text(
              'السن: ${_member.age}   |   الهاتف: ${_member.phone}'
              '   |   الكارت: ${_member.cardUid}',
              style: const TextStyle(color: AppColors.muted),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  onPressed: _busy ? null : () => _run(_checkIn),
                  icon: const Icon(Icons.check),
                  label: const Text('تسجيل حضور'),
                ),
                OutlinedButton.icon(
                  onPressed: _busy ? null : () => _run(_renew),
                  icon: const Icon(Icons.autorenew),
                  label: const Text('تجديد'),
                ),
                OutlinedButton.icon(
                  onPressed: _busy ? null : () => _run(_edit),
                  icon: const Icon(Icons.edit),
                  label: const Text('تعديل البيانات'),
                ),
                OutlinedButton.icon(
                  onPressed: _busy ? null : _delete,
                  icon: const Icon(Icons.delete, color: AppColors.danger),
                  label: const Text('حذف العضو'),
                ),
              ],
            ),
            if (_message != null) ...[
              const SizedBox(height: 8),
              Text(_message!, style: const TextStyle(color: AppColors.accent)),
            ],
            const Divider(height: 32),
            const Text('الباقات', style: TextStyle(fontSize: 18)),
            for (final s in _subscriptions)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  '${formatDate(s.startDate)} - ${formatDate(s.endDate)}',
                ),
                subtitle: Text(
                  'المتبقي ${s.remainingSessions} من ${s.totalSessions}'
                  '   |   ${formatMoney(s.paidPiasters)}',
                ),
                trailing: SubscriptionBadge(stateOf(s, today)),
              ),
            const Divider(height: 32),
            Text(
              'الحضور (${_attendance.length})',
              style: const TextStyle(fontSize: 18),
            ),
            for (final a in _attendance)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Text(
                  '${formatDate(a.attendedAt)}   ${formatTime(a.attendedAt)}',
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('إغلاق'),
        ),
      ],
    );
  }
}
