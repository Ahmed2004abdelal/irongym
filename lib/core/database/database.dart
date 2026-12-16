// بعد أي تعديل هنا شغّل: dart run build_runner build
import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'database.g.dart';

class Members extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get cardUid => text().unique()();
  TextColumn get name => text()();
  IntColumn get age => integer()();
  TextColumn get phone => text()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class Subscriptions extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get memberId => integer().references(Members, #id)();
  IntColumn get paidPiasters => integer()(); // المبلغ بالقروش
  IntColumn get totalSessions => integer()();
  IntColumn get remainingSessions => integer()();
  DateTimeColumn get startDate => dateTime()();
  DateTimeColumn get endDate => dateTime()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  List<String> get customConstraints => [
    'CHECK (remaining_sessions >= 0)',
    'CHECK (remaining_sessions <= total_sessions)',
  ];
}

@DataClassName('AttendanceRecord')
class Attendance extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get memberId => integer().references(Members, #id)();
  IntColumn get subscriptionId => integer().references(Subscriptions, #id)();
  DateTimeColumn get attendedAt => dateTime()();
}

/// حصة فردي: من غير كارت ولا اشتراك
class SingleSessions extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get paidPiasters => integer()(); // السعر وقت البيع
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class Prices extends Table {
  TextColumn get item => text()();
  IntColumn get piasters => integer()();

  @override
  Set<Column> get primaryKey => {item};
}

/// إجمالي حضور كل يوم اتأرشفت تفاصيله
class AttendanceTotals extends Table {
  DateTimeColumn get day => dateTime()();
  IntColumn get visits => integer()();

  @override
  Set<Column> get primaryKey => {day};
}

/// بداية اليوم (بالتوقيت المحلي) كـ Unix time
const _daySql =
    "CAST(strftime('%s', attended_at, 'unixepoch', 'localtime', "
    "'start of day', 'utc') AS INTEGER)";

const _singleSessionItem = 'single_session';

/// رقم الكارت للعضو المحذوف
const _deletedPrefix = 'deleted:';

enum ScanStatus {
  newCard, // افتح dialog فاضي
  needsRenewal, // افتح dialog التجديد
  notStarted, // اشتراكه لسه مبدأش
  checkedIn, // اتخصمت حصة
  alreadyCheckedIn, // اتسجل خلال آخر ساعة، لازم تأكيد قبل الخصم
}

class ScanResult {
  ScanResult(this.status, {this.member, this.subscription, this.lastCheckIn});

  final ScanStatus status;
  final Member? member;
  final Subscription? subscription;

  /// وقت آخر حضور، في حالة alreadyCheckedIn بس
  final DateTime? lastCheckIn;
}

class CheckIn {
  CheckIn(this.name, this.time);

  final String name;
  final DateTime time;
}

enum SubscriptionState { active, upcoming, sessionsFinished, expired }

/// حالة الاشتراك: بيخلص بالحصص أو بالتاريخ، أيهما أقرب
SubscriptionState stateOf(Subscription s, DateTime today) {
  if (s.remainingSessions <= 0) return SubscriptionState.sessionsFinished;
  if (s.endDate.isBefore(today)) return SubscriptionState.expired;
  if (s.startDate.isAfter(today)) return SubscriptionState.upcoming;
  return SubscriptionState.active;
}

/// الاشتراك اللي يتحسب دلوقتي: الشغال، وإلا اللي لسه هيبدأ، وإلا آخر واحد
Subscription? currentSubscription(List<Subscription> all, DateTime today) {
  if (all.isEmpty) return null;

  List<Subscription> inState(SubscriptionState state) =>
      all.where((s) => stateOf(s, today) == state).toList()
        ..sort((a, b) => a.endDate.compareTo(b.endDate));

  final active = inState(SubscriptionState.active);
  if (active.isNotEmpty) return active.first;
  final upcoming = inState(SubscriptionState.upcoming);
  if (upcoming.isNotEmpty) return upcoming.first;
  return all.reduce((a, b) => a.id > b.id ? a : b);
}

class MemberSummary {
  MemberSummary(this.member, this.subscriptions);

  final Member member;
  final List<Subscription> subscriptions;
}

class DayTotals {
  int revenue = 0; // بالقروش
  int subscriptions = 0;
  int attendance = 0;
  int newMembers = 0;
  int singleSessions = 0;
  int singleRevenue = 0; // بالقروش، وداخل في revenue
}

/// إجماليات كل يوم جوه الفترة. الأيام اللي مفيهاش حاجة مش موجودة.
class PeriodReport {
  final days = <DateTime, DayTotals>{};

  DayTotals _of(DateTime t) => days.putIfAbsent(dayOnly(t), DayTotals.new);

  int get revenue => days.values.fold(0, (a, d) => a + d.revenue);
  int get subscriptions => days.values.fold(0, (a, d) => a + d.subscriptions);
  int get attendance => days.values.fold(0, (a, d) => a + d.attendance);
  int get newMembers => days.values.fold(0, (a, d) => a + d.newMembers);
  int get singleSessions =>
      days.values.fold(0, (a, d) => a + d.singleSessions);
  int get singleRevenue => days.values.fold(0, (a, d) => a + d.singleRevenue);
}

DateTime dayOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// بديل drift_flutter (Flutter 3.19 / Windows 7). نفس الملف ونفس المكان القديم.
QueryExecutor _openConnection() => LazyDatabase(() async {
  final dir = await getApplicationSupportDirectory();
  await dir.create(recursive: true);
  return NativeDatabase.createInBackground(
    File(p.join(dir.path, 'gym_database.sqlite')),
  );
});

@DriftDatabase(
  tables: [
    Members,
    Subscriptions,
    Attendance,
    SingleSessions,
    Prices,
    AttendanceTotals,
  ],
)
class AppDatabase extends _$AppDatabase {
  /// [executor] بيتبعت في الاختبارات بس.
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await _createIndexes();
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.createTable(singleSessions);
        await m.createTable(prices);
        await _createIndexes();
      }
      if (from < 3) await m.createTable(attendanceTotals);
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  /// علشان البرنامج يفضل سريع لما الداتا تكبر
  Future<void> _createIndexes() async {
    for (final sql in [
      'attendance_member ON attendance (member_id, attended_at)',
      'attendance_time ON attendance (attended_at)',
      'subscriptions_member ON subscriptions (member_id)',
    ]) {
      await customStatement('CREATE INDEX IF NOT EXISTS $sql');
    }
  }

  /// سعر الحصة الفردي بالقروش، أو null لو لسه متحددش
  Future<int?> singleSessionPrice() async {
    final row = await (select(prices)
          ..where((r) => r.item.equals(_singleSessionItem)))
        .getSingleOrNull();
    return row?.piasters;
  }

  Future<void> setSingleSessionPrice(int piasters) =>
      into(prices).insertOnConflictUpdate(
        PricesCompanion.insert(item: _singleSessionItem, piasters: piasters),
      );

  Future<void> addSingleSession(int piasters) => into(singleSessions)
      .insert(SingleSessionsCompanion.insert(paidPiasters: piasters));

  /// عدد الحصص الفردي النهارده
  Stream<int> watchTodaySingleSessions() => (select(singleSessions)
        ..where(
          (s) => s.createdAt.isBiggerOrEqualValue(dayOnly(DateTime.now())),
        ))
      .watch()
      .map((rows) => rows.length);

  Future<Member?> findByCard(String cardUid) => (select(
    members,
  )..where((m) => m.cardUid.equals(cardUid))).getSingleOrNull();

  /// حضور النهارده (مشتركين + حصص فردي)، الأحدث الأول
  Stream<List<CheckIn>> watchTodayCheckIns() {
    final today = Variable<DateTime>(dayOnly(DateTime.now()));

    return customSelect(
      'SELECT m.name AS name, a.attended_at AS time FROM attendance a '
      'JOIN members m ON m.id = a.member_id WHERE a.attended_at >= ? '
      'UNION ALL '
      "SELECT 'حصة فردية', created_at FROM single_sessions "
      'WHERE created_at >= ? '
      'ORDER BY time DESC',
      variables: [today, today],
      readsFrom: {attendance, members, singleSessions},
    ).watch().map(
      (rows) => [
        for (final row in rows)
          CheckIn(row.read<String>('name'), row.read<DateTime>('time')),
      ],
    );
  }

  Stream<int?> watchSingleSessionPrice() => (select(prices)
        ..where((r) => r.item.equals(_singleSessionItem)))
      .watchSingleOrNull()
      .map((row) => row?.piasters);

  /// العضو بيختفي والكارت بيفضى لعضو جديد. الاشتراكات والحضور بيفضلوا
  /// علشان إيرادات التقارير القديمة ما تتغيرش.
  Future<void> deleteMember(int memberId) =>
      (update(members)..where((m) => m.id.equals(memberId))).write(
        MembersCompanion(
          cardUid: Value('$_deletedPrefix$memberId'),
          phone: const Value(''),
        ),
      );

  /// تتنادى أول ما الكارت يتضرب.
  /// [force] بيخصم حصة حتى لو اتسجل خلال آخر ساعة (بعد تأكيد الموظف).
  Future<ScanResult> scanCard(String cardUid, {bool force = false}) =>
      transaction(() async {
        final member = await findByCard(cardUid);
        if (member == null) return ScanResult(ScanStatus.newCard);

        final now = DateTime.now();
        final today = dayOnly(now);

        final active = currentSubscription(
          await subscriptionsOf(member.id),
          today,
        );
        if (active == null) {
          return ScanResult(ScanStatus.needsRenewal, member: member);
        }
        switch (stateOf(active, today)) {
          case SubscriptionState.sessionsFinished:
          case SubscriptionState.expired:
            return ScanResult(
              ScanStatus.needsRenewal,
              member: member,
              subscription: active,
            );
          case SubscriptionState.upcoming:
            return ScanResult(
              ScanStatus.notStarted,
              member: member,
              subscription: active,
            );
          case SubscriptionState.active:
            break;
        }

        // لو اتسجل خلال آخر ساعة مانخصمش من غير تأكيد
        if (!force) {
          final since = now.subtract(const Duration(hours: 1));
          final recent =
              await (select(attendance)
                    ..where(
                      (a) =>
                          a.memberId.equals(member.id) &
                          a.attendedAt.isBiggerThanValue(since),
                    )
                    ..orderBy([(a) => OrderingTerm.desc(a.attendedAt)])
                    ..limit(1))
                  .getSingleOrNull();
          if (recent != null) {
            return ScanResult(
              ScanStatus.alreadyCheckedIn,
              member: member,
              subscription: active,
              lastCheckIn: recent.attendedAt,
            );
          }
        }

        final updated = active.copyWith(
          remainingSessions: active.remainingSessions - 1,
        );
        await update(subscriptions).replace(updated);
        await into(attendance).insert(
          AttendanceCompanion.insert(
            memberId: member.id,
            subscriptionId: active.id,
            attendedAt: now,
          ),
        );

        return ScanResult(
          ScanStatus.checkedIn,
          member: member,
          subscription: updated,
        );
      });

  /// زرار الحفظ في الـ dialog (عضو جديد أو تجديد)
  Future<void> saveSubscription({
    required String cardUid,
    required String name,
    required int age,
    required String phone,
    required int paidPiasters,
    required int sessions,
    required DateTime start,
    required DateTime end,
  }) => transaction(() async {
    final existing = await findByCard(cardUid);
    final int memberId;

    if (existing == null) {
      memberId = await into(members).insert(
        MembersCompanion.insert(
          cardUid: cardUid,
          name: name,
          age: age,
          phone: phone,
        ),
      );
    } else {
      memberId = existing.id;
      await update(members)
          .replace(existing.copyWith(name: name, age: age, phone: phone));
    }

    await into(subscriptions).insert(
      SubscriptionsCompanion.insert(
        memberId: memberId,
        paidPiasters: paidPiasters,
        totalSessions: sessions,
        remainingSessions: sessions,
        startDate: dayOnly(start),
        endDate: dayOnly(end),
      ),
    );
  });

  /// الأحدث الأول
  Future<List<Subscription>> subscriptionsOf(int memberId) =>
      (select(subscriptions)
            ..where((s) => s.memberId.equals(memberId))
            ..orderBy([(s) => OrderingTerm.desc(s.id)]))
          .get();

  /// الأحدث الأول
  Future<List<AttendanceRecord>> attendanceOf(int memberId) =>
      (select(attendance)
            ..where((a) => a.memberId.equals(memberId))
            ..orderBy([(a) => OrderingTerm.desc(a.attendedAt)]))
          .get();

  /// كل الأعضاء واشتراكاتهم، وبتتحدث لوحدها مع أي تغيير
  Stream<List<MemberSummary>> watchMembers() {
    final query = select(members).join([
      leftOuterJoin(
        subscriptions,
        subscriptions.memberId.equalsExp(members.id),
      ),
    ])
      ..where(members.cardUid.like('$_deletedPrefix%').not())
      ..orderBy([OrderingTerm.asc(members.name)]);

    return query.watch().map((rows) {
      final result = <int, MemberSummary>{};
      for (final row in rows) {
        final member = row.readTable(members);
        final summary = result.putIfAbsent(
          member.id,
          () => MemberSummary(member, []),
        );
        final subscription = row.readTableOrNull(subscriptions);
        if (subscription != null) summary.subscriptions.add(subscription);
      }
      return result.values.toList();
    });
  }

  /// بيرمي خطأ لو رقم الكارت متسجل لعضو تاني
  Future<void> updateMember(Member member) => update(members).replace(member);

  /// تقرير الفترة من [from] (شامل) لحد [to] (مش شامل)
  Future<PeriodReport> periodReport(DateTime from, DateTime to) async {
    final report = PeriodReport();

    final paid =
        await (select(subscriptions)..where(
              (s) =>
                  s.createdAt.isBiggerOrEqualValue(from) &
                  s.createdAt.isSmallerThanValue(to),
            ))
            .get();
    for (final s in paid) {
      final day = report._of(s.createdAt);
      day.revenue += s.paidPiasters;
      day.subscriptions++;
    }

    final singles =
        await (select(singleSessions)..where(
              (s) =>
                  s.createdAt.isBiggerOrEqualValue(from) &
                  s.createdAt.isSmallerThanValue(to),
            ))
            .get();
    for (final s in singles) {
      final day = report._of(s.createdAt);
      day.revenue += s.paidPiasters;
      day.singleRevenue += s.paidPiasters;
      day.singleSessions++;
    }

    // التجميع جوه قاعدة البيانات علشان تقرير السنة يفضل سريع
    final visits = await customSelect(
      'SELECT $_daySql AS day, COUNT(*) AS visits FROM attendance '
      'WHERE attended_at >= ? AND attended_at < ? GROUP BY 1',
      variables: [Variable<DateTime>(from), Variable<DateTime>(to)],
    ).get();
    for (final row in visits) {
      report._of(row.read<DateTime>('day')).attendance +=
          row.read<int>('visits');
    }

    final archived =
        await (select(attendanceTotals)..where(
              (t) =>
                  t.day.isBiggerOrEqualValue(from) &
                  t.day.isSmallerThanValue(to),
            ))
            .get();
    for (final t in archived) {
      report._of(t.day).attendance += t.visits;
    }

    final joined =
        await (select(members)..where(
              (m) =>
                  m.createdAt.isBiggerOrEqualValue(from) &
                  m.createdAt.isSmallerThanValue(to),
            ))
            .get();
    for (final m in joined) {
      report._of(m.createdAt).newMembers++;
    }
    return report;
  }

  /// أول سنة فيها بيانات، علشان اختيار سنة التقرير
  Future<int> firstYear() async {
    final first =
        await (select(members)
              ..orderBy([(m) => OrderingTerm.asc(m.createdAt)])
              ..limit(1))
            .getSingleOrNull();
    final single =
        await (select(singleSessions)
              ..orderBy([(s) => OrderingTerm.asc(s.createdAt)])
              ..limit(1))
            .getSingleOrNull();
    final years = [
      DateTime.now().year,
      if (first != null) first.createdAt.year,
      if (single != null) single.createdAt.year,
    ]..sort();
    return years.first;
  }

  /// بينقل تفاصيل الحضور الأقدم من سنة لملف [archivePath]
  /// ويسيب إجمالي كل يوم علشان التقارير. بيرجع عدد السجلات المنقولة.
  Future<int> archiveOldAttendance(String archivePath, {DateTime? now}) async {
    final today = now ?? DateTime.now();
    final cutoff = DateTime(today.year - 1, today.month, today.day);
    final before = [Variable<DateTime>(cutoff)];

    final old = await (select(attendance)
          ..where((a) => a.attendedAt.isSmallerThanValue(cutoff))
          ..limit(1))
        .get();
    if (old.isEmpty) return 0;

    // ATTACH لازم يبقى بره الـ transaction
    await customStatement('ATTACH DATABASE ? AS archive', [archivePath]);
    try {
      await customStatement(
        'CREATE TABLE IF NOT EXISTS archive.attendance ('
        'id INTEGER PRIMARY KEY, member_id INTEGER NOT NULL, '
        'subscription_id INTEGER NOT NULL, attended_at INTEGER NOT NULL)',
      );
      return await transaction(() async {
        await customInsert(
          'INSERT OR IGNORE INTO archive.attendance '
          'SELECT id, member_id, subscription_id, attended_at '
          'FROM main.attendance WHERE attended_at < ?',
          variables: before,
        );
        await customInsert(
          'INSERT INTO attendance_totals (day, visits) '
          'SELECT $_daySql, COUNT(*) FROM main.attendance '
          'WHERE attended_at < ? GROUP BY 1 '
          'ON CONFLICT(day) DO UPDATE SET visits = visits + excluded.visits',
          variables: before,
          updates: {attendanceTotals},
        );
        return (delete(attendance)
              ..where((a) => a.attendedAt.isSmallerThanValue(cutoff)))
            .go();
      });
    } finally {
      await customStatement('DETACH DATABASE archive');
    }
  }

  /// نسخة كاملة من قاعدة البيانات في ملف جديد
  Future<void> backupTo(String path) =>
      customStatement('VACUUM INTO ?', [path]);
}
