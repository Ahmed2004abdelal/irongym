import 'package:flutter/material.dart';

import '../../../core/database/database.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';

enum ReportRange { day, week, month, year }

const _monthNames = [
  'يناير',
  'فبراير',
  'مارس',
  'أبريل',
  'مايو',
  'يونيو',
  'يوليو',
  'أغسطس',
  'سبتمبر',
  'أكتوبر',
  'نوفمبر',
  'ديسمبر',
];

/// أول يوم في الأسبوع: السبت
DateTime _weekStart(DateTime d) =>
    DateTime(d.year, d.month, d.day - ((d.weekday + 1) % 7));

/// بداية الفترة (شاملة) ونهايتها (مش شاملة) حسب التاريخ المختار.
/// الشهر والسنة بالتقويم (من 1 لآخر الشهر)، مش 30 يوم من أي تاريخ.
(DateTime, DateTime) rangeOf(ReportRange range, DateTime anchor) {
  switch (range) {
    case ReportRange.day:
      final day = dayOnly(anchor);
      return (day, DateTime(day.year, day.month, day.day + 1));
    case ReportRange.week:
      final start = _weekStart(anchor);
      return (start, DateTime(start.year, start.month, start.day + 7));
    case ReportRange.month:
      return (
        DateTime(anchor.year, anchor.month),
        DateTime(anchor.year, anchor.month + 1),
      );
    case ReportRange.year:
      return (DateTime(anchor.year), DateTime(anchor.year + 1));
  }
}

/// تاريخ جوه الفترة اللي قبلها أو بعدها
DateTime _shift(ReportRange range, DateTime anchor, int step) {
  switch (range) {
    case ReportRange.day:
      return DateTime(anchor.year, anchor.month, anchor.day + step);
    case ReportRange.week:
      return DateTime(anchor.year, anchor.month, anchor.day + 7 * step);
    case ReportRange.month:
      return DateTime(anchor.year, anchor.month + step);
    case ReportRange.year:
      return DateTime(anchor.year + step);
  }
}

String _title(ReportRange range, DateTime anchor) {
  final (from, to) = rangeOf(range, anchor);
  final last = DateTime(to.year, to.month, to.day - 1);
  switch (range) {
    case ReportRange.day:
      return formatDate(from);
    case ReportRange.week:
      return '${formatDate(from)}  ←  ${formatDate(last)}';
    case ReportRange.month:
      return '${_monthNames[from.month - 1]} ${from.year}';
    case ReportRange.year:
      return '${from.year}';
  }
}

class ReportsPage extends StatefulWidget {
  const ReportsPage({super.key, required this.database});

  final AppDatabase database;

  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {
  ReportRange _range = ReportRange.month;
  DateTime _anchor = DateTime.now();
  late Future<PeriodReport> _report;

  static const _labels = {
    ReportRange.day: 'يوم',
    ReportRange.week: 'أسبوع',
    ReportRange.month: 'شهر',
    ReportRange.year: 'سنة',
  };

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    final (from, to) = rangeOf(_range, _anchor);
    _report = widget.database.periodReport(from, to);
  }

  bool get _isCurrent {
    final (_, to) = rangeOf(_range, _anchor);
    return !to.isBefore(DateTime.now());
  }

  void _setRange(ReportRange range) {
    setState(() {
      _range = range;
      // كل نوع بيبدأ من الفترة الحالية
      _anchor = DateTime.now();
      _load();
    });
  }

  void _move(int step) {
    setState(() {
      _anchor = _shift(_range, _anchor, step);
      _load();
    });
  }

  Widget _card(String label, String value) {
    return Container(
      width: 200,
      padding: const EdgeInsets.all(16),
      decoration: panelDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: AppColors.muted)),
          Text(
            value,
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900),
          ),
        ],
      ),
    );
  }

  /// صفوف الجدول: سنة = شهر شهر، غير كده = يوم يوم
  List<DataRow> _rows(PeriodReport report) {
    final (from, to) = rangeOf(_range, _anchor);
    final rows = <DataRow>[];

    DataRow row(
      String label,
      int revenue,
      int subs,
      int visits,
      int singles,
    ) => DataRow(
      cells: [
        DataCell(Text(label)),
        DataCell(Text(formatMoney(revenue))),
        DataCell(Text('$subs')),
        DataCell(Text('$visits')),
        DataCell(Text('$singles')),
      ],
    );

    if (_range == ReportRange.year) {
      for (var month = 1; month <= 12; month++) {
        var revenue = 0, subs = 0, visits = 0, singles = 0;
        for (final entry in report.days.entries) {
          if (entry.key.month != month) continue;
          revenue += entry.value.revenue;
          subs += entry.value.subscriptions;
          visits += entry.value.attendance;
          singles += entry.value.singleSessions;
        }
        rows.add(
          row(_monthNames[month - 1], revenue, subs, visits, singles),
        );
      }
    } else {
      for (
        var day = from;
        day.isBefore(to);
        day = DateTime(day.year, day.month, day.day + 1)
      ) {
        final totals = report.days[day];
        rows.add(
          row(
            formatDate(day),
            totals?.revenue ?? 0,
            totals?.subscriptions ?? 0,
            totals?.attendance ?? 0,
            totals?.singleSessions ?? 0,
          ),
        );
      }
    }
    return rows;
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final range in ReportRange.values)
                ChoiceChip(
                  label: Text(_labels[range]!),
                  selected: _range == range,
                  onSelected: (_) => _setRange(range),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              IconButton(
                tooltip: 'السابق',
                icon: const Icon(Icons.chevron_right),
                onPressed: () => _move(-1),
              ),
              Expanded(
                child: Text(
                  _title(_range, _anchor),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'التالي',
                icon: const Icon(Icons.chevron_left),
                onPressed: _isCurrent ? null : () => _move(1),
              ),
            ],
          ),
          const SizedBox(height: 16),
          FutureBuilder<PeriodReport>(
            future: _report,
            builder: (context, snapshot) {
              final report = snapshot.data;
              if (report == null) {
                return const Center(child: CircularProgressIndicator());
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    children: [
                      _card('الإيرادات', formatMoney(report.revenue)),
                      _card('الاشتراكات', '${report.subscriptions}'),
                      _card('أعضاء جدد', '${report.newMembers}'),
                      _card('مرات الحضور', '${report.attendance}'),
                      _card('الحصص الفردية', '${report.singleSessions}'),
                      _card(
                        'إيرادات الفردي',
                        formatMoney(report.singleRevenue),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  // scroll أفقي علشان الجدول ما يتقصش في الشاشة الصغيرة
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      columns: [
                        DataColumn(
                          label: Text(
                            _range == ReportRange.year ? 'الشهر' : 'اليوم',
                          ),
                        ),
                        const DataColumn(label: Text('الإيرادات')),
                        const DataColumn(label: Text('الاشتراكات')),
                        const DataColumn(label: Text('الحضور')),
                        const DataColumn(label: Text('الحصص الفردية')),
                      ],
                      rows: _rows(report),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
