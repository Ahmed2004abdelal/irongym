import 'package:flutter/material.dart';

import '../../../core/database/database.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../renew/presentation/renew_flow.dart';
import '../../renew/presentation/subscription_dialog.dart';
import 'price_dialog.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.database});

  final AppDatabase database;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _cardController = TextEditingController();
  final _cardFocus = FocusNode();
  late Stream<List<CheckIn>> _todayCheckIns;
  late final Stream<int> _todaySingles;
  late final Stream<int?> _singlePrice;
  ScanResult? _result;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _todayCheckIns = widget.database.watchTodayCheckIns();
    _todaySingles = widget.database.watchTodaySingleSessions();
    _singlePrice = widget.database.watchSingleSessionPrice();
    _focusCardField();
  }

  @override
  void dispose() {
    _cardController.dispose();
    _cardFocus.dispose();
    super.dispose();
  }

  void _focusCardField() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _cardFocus.requestFocus();
    });
  }

  Future<void> _onCardScanned(String value) async {
    final cardUid = value.trim();
    _cardController.clear();
    if (cardUid.isEmpty || _busy) return;
    _busy = true;

    try {
      final result = await widget.database.scanCard(cardUid);
      if (!mounted) return;
      setState(() {
        _result = result;
        // علشان القايمة تفضل صح لو البرنامج مفتوح من امبارح
        _todayCheckIns = widget.database.watchTodayCheckIns();
      });

      if (result.status == ScanStatus.newCard) {
        final saved = await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder: (_) =>
              SubscriptionDialog(database: widget.database, cardUid: cardUid),
        );
        _afterSave(saved ?? false);
      } else if (result.status == ScanStatus.needsRenewal) {
        await _renew(result);
      }
    } catch (error) {
      debugPrint('scan failed: $error');
      if (mounted) _showMessage('حصلت مشكلة، جرّب تضرب الكارت تاني');
    } finally {
      _busy = false;
      _focusCardField();
    }
  }

  Future<void> _addSingleSession() async {
    if (_busy) return;
    _busy = true;
    try {
      var price = await widget.database.singleSessionPrice();
      if (!mounted) return;
      // أول مرة: لازم نحدد السعر الأول
      price ??= await _askPrice(null);
      if (price == null || !mounted) return;

      // من غير autofocus علشان ضربة كارت بالغلط ما تأكدش البيع
      final ok = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('حصة فردي'),
          content: Text('تسجيل حصة فردي بـ ${formatMoney(price!)}؟'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('تأكيد'),
            ),
          ],
        ),
      );
      if (ok != true) return;
      await widget.database.addSingleSession(price);
      if (mounted) _showMessage('اتسجلت حصة فردي');
    } catch (error) {
      debugPrint('single session failed: $error');
      if (mounted) _showMessage('التسجيل فشل، جرّب تاني');
    } finally {
      _busy = false;
      _focusCardField();
    }
  }

  Future<void> _editPrice() async {
    if (_busy) return;
    _busy = true;
    try {
      final current = await widget.database.singleSessionPrice();
      if (mounted) await _askPrice(current);
    } catch (error) {
      debugPrint('price failed: $error');
      if (mounted) _showMessage('حفظ السعر فشل');
    } finally {
      _busy = false;
      _focusCardField();
    }
  }

  /// بيحفظ السعر الجديد ويرجعه، أو null لو اتلغى
  Future<int?> _askPrice(int? current) async {
    final price = await showDialog<int>(
      context: context,
      builder: (_) => PriceDialog(initialPiasters: current),
    );
    if (price != null) await widget.database.setSingleSessionPrice(price);
    return price;
  }

  /// رسالة "الاشتراك خلص" وبعدها dialog التجديد
  Future<void> _renew(ScanResult result) async {
    final saved = await showExpiredAndRenew(
      context,
      widget.database,
      result.member!,
      result.subscription,
    );
    _afterSave(saved);
  }

  void _afterSave(bool saved) {
    if (!saved || !mounted) return;
    setState(() => _result = null);
    _showMessage('اتحفظ. اضرب الكارت تاني لتسجيل الحضور');
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final result = _result;

    final scanArea = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildScanField(),
        const SizedBox(height: 16),
        Wrap(
          spacing: 12,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            StreamBuilder<int?>(
              stream: _singlePrice,
              builder: (context, snapshot) => FilledButton.icon(
                onPressed: _addSingleSession,
                icon: const Icon(Icons.add),
                label: Text(
                  snapshot.data == null
                      ? 'حصة فردي'
                      : 'حصة فردي (${formatMoney(snapshot.data!)})',
                ),
              ),
            ),
            OutlinedButton.icon(
              onPressed: _editPrice,
              icon: const Icon(Icons.edit),
              label: const Text('سعر الحصة الفردي'),
            ),
            StreamBuilder<int>(
              stream: _todaySingles,
              builder: (context, snapshot) =>
                  Text('فردي النهارده: ${snapshot.data ?? 0}'),
            ),
          ],
        ),
        const SizedBox(height: 24),
        if (result == null)
          const Padding(
            padding: EdgeInsets.all(32),
            child: Text(
              'في انتظار الكارت...',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 24, color: AppColors.muted),
            ),
          )
        else
          _ResultView(
            result,
            onRenew: () async {
              await _renew(result);
              _focusCardField();
            },
          ),
      ],
    );
    final todayList = _TodayList(_todayCheckIns);

    return LayoutBuilder(
      builder: (context, constraints) {
        // شاشة واسعة: القايمة جنب الكارت. ضيقة: القايمة تحته.
        if (constraints.maxWidth >= 800) {
          return Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: SingleChildScrollView(child: scanArea)),
                const SizedBox(width: 24),
                SizedBox(width: 280, child: todayList),
              ],
            ),
          );
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              scanArea,
              const SizedBox(height: 16),
              SizedBox(height: 300, child: todayList),
            ],
          ),
        );
      },
    );
  }

  Widget _buildScanField() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: panelDecoration(border: AppColors.accent),
      child: Column(
        children: [
          const Icon(Icons.contactless, size: 56, color: AppColors.accent),
          const SizedBox(height: 8),
          const Text(
            'اضرب الكارت',
            style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _cardController,
            focusNode: _cardFocus,
            textAlign: TextAlign.center,
            textDirection: TextDirection.ltr,
            decoration: const InputDecoration(
              hintText: 'رقم الكارت',
              border: OutlineInputBorder(),
            ),
            // الاتنين دول بيمنعوا الحقل يفقد الـ focus
            onEditingComplete: () {},
            onTapOutside: (_) {},
            onSubmitted: _onCardScanned,
          ),
        ],
      ),
    );
  }
}

class _ResultView extends StatelessWidget {
  const _ResultView(this.result, {required this.onRenew});

  final ScanResult result;
  final VoidCallback onRenew;

  @override
  Widget build(BuildContext context) {
    final (color, icon, title) = switch (result.status) {
      ScanStatus.newCard => (AppColors.accent, Icons.person_add, 'كارت جديد'),
      ScanStatus.needsRenewal => (
        AppColors.danger,
        Icons.cancel,
        'الاشتراك خلص ومحتاج تجديد',
      ),
      ScanStatus.notStarted => (
        AppColors.warning,
        Icons.schedule,
        'الاشتراك لسه مبدأش',
      ),
      ScanStatus.checkedIn => (
        AppColors.success,
        Icons.check_circle,
        'تم تسجيل الحضور وخصم حصة',
      ),
      ScanStatus.alreadyCheckedIn => (
        AppColors.warning,
        Icons.info,
        'اتسجل من لحظات، مفيش خصم',
      ),
    };
    final member = result.member;
    final subscription = result.subscription;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: panelDecoration(border: color),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 40),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
          if (member != null) ...[
            const SizedBox(height: 16),
            Text(
              member.name,
              style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w900),
            ),
            Text(
              'السن: ${member.age}   |   الهاتف: ${member.phone}',
              style: const TextStyle(color: AppColors.muted, fontSize: 18),
            ),
          ],
          if (subscription != null) ...[
            const SizedBox(height: 24),
            const Text('الحصص المتبقية'),
            Text(
              '${subscription.remainingSessions} من ${subscription.totalSessions}',
              style: TextStyle(
                fontSize: 64,
                fontWeight: FontWeight.w900,
                color: color,
              ),
            ),
            LinearProgressIndicator(
              value: subscription.totalSessions == 0
                  ? 0
                  : subscription.remainingSessions / subscription.totalSessions,
              minHeight: 10,
              color: color,
              backgroundColor: AppColors.border,
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 32,
              runSpacing: 8,
              children: [
                Text('البداية: ${formatDate(subscription.startDate)}'),
                Text('الانتهاء: ${formatDate(subscription.endDate)}'),
                Text('المدفوع: ${formatMoney(subscription.paidPiasters)}'),
              ],
            ),
            if (result.status != ScanStatus.needsRenewal &&
                subscription.remainingSessions <= 2) ...[
              const SizedBox(height: 16),
              const Row(
                children: [
                  Icon(Icons.warning_amber, color: AppColors.warning),
                  SizedBox(width: 8),
                  Text(
                    'الرصيد قرب يخلص',
                    style: TextStyle(color: AppColors.warning),
                  ),
                ],
              ),
            ],
          ],
          if (result.status == ScanStatus.needsRenewal) ...[
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onRenew,
              icon: const Icon(Icons.autorenew),
              label: const Text('تجديد الاشتراك'),
            ),
          ],
        ],
      ),
    );
  }
}

class _TodayList extends StatelessWidget {
  const _TodayList(this.checkIns);

  final Stream<List<CheckIn>> checkIns;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: panelDecoration(),
      // Material علشان ListTile يترسم فوق خلفية الكارت
      child: Material(
        type: MaterialType.transparency,
        child: StreamBuilder<List<CheckIn>>(
          stream: checkIns,
          builder: (context, snapshot) {
            final items = snapshot.data ?? const <CheckIn>[];

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'حضور النهارده (${items.length})',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: ListView.builder(
                    itemCount: items.length,
                    itemBuilder: (context, index) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(items[index].name),
                      trailing: Text(formatTime(items[index].time)),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
