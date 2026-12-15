import 'package:material_ui/material_ui.dart';

import '../../../core/database/database.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import 'member_details_dialog.dart';
import 'subscription_badge.dart';

class MembersPage extends StatefulWidget {
  const MembersPage({super.key, required this.database});

  final AppDatabase database;

  @override
  State<MembersPage> createState() => _MembersPageState();
}

class _MembersPageState extends State<MembersPage> {
  late final Stream<List<MemberSummary>> _members = widget.database
      .watchMembers();
  String _search = '';

  /// null يعني الكل
  SubscriptionState? _filter;

  static const _filters = <(String, SubscriptionState?)>[
    ('الكل', null),
    ('فعال', SubscriptionState.active),
    ('المدة انتهت', SubscriptionState.expired),
    ('الحصص خلصت', SubscriptionState.sessionsFinished),
    ('لسه مبدأش', SubscriptionState.upcoming),
  ];

  bool _matches(MemberSummary summary, DateTime today) {
    final query = normalizeDigits(_search).toLowerCase();
    final member = summary.member;
    if (query.isNotEmpty &&
        !member.name.toLowerCase().contains(query) &&
        !member.phone.contains(query) &&
        !member.cardUid.contains(query)) {
      return false;
    }
    if (_filter == null) return true;
    final current = currentSubscription(summary.subscriptions, today);
    return current != null && stateOf(current, today) == _filter;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            onChanged: (value) => setState(() => _search = value),
            decoration: const InputDecoration(
              hintText: 'ابحث بالاسم أو الهاتف أو رقم الكارت',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (label, state) in _filters)
                ChoiceChip(
                  label: Text(label),
                  selected: _filter == state,
                  onSelected: (_) => setState(() => _filter = state),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: StreamBuilder<List<MemberSummary>>(
              stream: _members,
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final today = dayOnly(DateTime.now());
                final items = snapshot.data!
                    .where((m) => _matches(m, today))
                    .toList();
                if (items.isEmpty) {
                  return const Center(child: Text('مفيش مشتركين'));
                }
                return ListView.builder(
                  itemCount: items.length,
                  itemBuilder: (context, index) =>
                      _buildRow(items[index], today),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRow(MemberSummary summary, DateTime today) {
    final member = summary.member;
    final current = currentSubscription(summary.subscriptions, today);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => showDialog<void>(
            context: context,
            builder: (_) =>
                MemberDetailsDialog(database: widget.database, member: member),
          ),
          // Wrap علشان الصف ينزل على سطرين في الشاشة الصغيرة
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 24,
              runSpacing: 8,
              children: [
                SizedBox(
                  width: 220,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        member.name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        member.phone,
                        style: const TextStyle(color: AppColors.muted),
                      ),
                    ],
                  ),
                ),
                if (current != null) ...[
                  Text(
                    'الحصص: ${current.remainingSessions} من '
                    '${current.totalSessions}',
                  ),
                  Text('الانتهاء: ${formatDate(current.endDate)}'),
                  SubscriptionBadge(stateOf(current, today)),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
