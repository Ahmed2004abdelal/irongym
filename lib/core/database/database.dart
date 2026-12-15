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
}

/// إجماليات كل يوم جوه الفترة. الأيام اللي مفيهاش حاجة مش موجودة.
class PeriodReport {
  final days = <DateTime, DayTotals>{};

  DayTotals _of(DateTime t) => days.putIfAbsent(dayOnly(t), DayTotals.new);

  int get revenue => days.values.fold(0, (a, d) => a + d.revenue);
  int get subscriptions => days.values.fold(0, (a, d) => a + d.subscriptions);
  int get attendance => days.values.fold(0, (a, d) => a + d.attendance);
  int get newMembers => days.values.fold(0, (a, d) => a + d.newMembers);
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

@DriftDatabase(tables: [Members, Subscriptions, Attendance])
class AppDatabase extends _$AppDatabase {
  /// [executor] بيتبعت في الاختبارات بس.
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  Future<Member?> findByCard(String cardUid) => (select(
    members,
  )..where((m) => m.cardUid.equals(cardUid))).getSingleOrNull();

  /// حضور النهارده، الأحدث الأول
  Stream<List<CheckIn>> watchTodayCheckIns() {
    final query =
        select(attendance).join([
            innerJoin(members, members.id.equalsExp(attendance.memberId)),
          ])
          ..where(
            attendance.attendedAt.isBiggerOrEqualValue(dayOnly(DateTime.now())),
          )
          ..orderBy([OrderingTerm.desc(attendance.attendedAt)]);

    return query.watch().map(
      (rows) => [
        for (final row in rows)
          CheckIn(
            row.readTable(members).name,
            row.readTable(attendance).attendedAt,
          ),
      ],
    );
  }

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
    ])..orderBy([OrderingTerm.asc(members.name)]);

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

    final visits =
        await (select(attendance)..where(
              (a) =>
                  a.attendedAt.isBiggerOrEqualValue(from) &
                  a.attendedAt.isSmallerThanValue(to),
            ))
            .get();
    for (final a in visits) {
      report._of(a.attendedAt).attendance++;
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
    return first?.createdAt.year ?? DateTime.now().year;
  }

  /// نسخة كاملة من قاعدة البيانات في ملف جديد
  Future<void> backupTo(String path) =>
      customStatement('VACUUM INTO ?', [path]);
}
