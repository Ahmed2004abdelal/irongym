// بعد أي تعديل هنا شغّل: dart run build_runner build
import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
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
  alreadyCheckedIn, // الكارت اتضرب مرتين ورا بعض
}

class ScanResult {
  ScanResult(this.status, {this.member, this.subscription});

  final ScanStatus status;
  final Member? member;
  final Subscription? subscription;
}

class CheckIn {
  CheckIn(this.name, this.time);

  final String name;
  final DateTime time;
}

DateTime _dayOnly(DateTime d) => DateTime(d.year, d.month, d.day);

@DriftDatabase(tables: [Members, Subscriptions, Attendance])
class AppDatabase extends _$AppDatabase {
  /// [executor] بيتبعت في الاختبارات بس.
  AppDatabase([QueryExecutor? executor])
      : super(executor ??
            driftDatabase(
              name: 'gym_database',
              native: const DriftNativeOptions(
                databaseDirectory: getApplicationSupportDirectory,
              ),
            ));

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );

  Future<Member?> findByCard(String cardUid) =>
      (select(members)..where((m) => m.cardUid.equals(cardUid)))
          .getSingleOrNull();

  /// حضور النهارده، الأحدث الأول
  Stream<List<CheckIn>> watchTodayCheckIns() {
    final query = select(attendance).join([
      innerJoin(members, members.id.equalsExp(attendance.memberId)),
    ])
      ..where(attendance.attendedAt
          .isBiggerOrEqualValue(_dayOnly(DateTime.now())))
      ..orderBy([OrderingTerm.desc(attendance.attendedAt)]);

    return query.watch().map((rows) => [
          for (final row in rows)
            CheckIn(
              row.readTable(members).name,
              row.readTable(attendance).attendedAt,
            ),
        ]);
  }

  /// تتنادى أول ما الكارت يتضرب
  Future<ScanResult> scanCard(String cardUid) => transaction(() async {
        final member = await findByCard(cardUid);
        if (member == null) return ScanResult(ScanStatus.newCard);

        final now = DateTime.now();
        final today = _dayOnly(now);

        // منع الخصم مرتين لو الكارت اتضرب تاني خلال دقيقتين
        final since = now.subtract(const Duration(minutes: 2));
        final recent = await (select(attendance)
              ..where((a) =>
                  a.memberId.equals(member.id) &
                  a.attendedAt.isBiggerThanValue(since))
              ..limit(1))
            .getSingleOrNull();
        if (recent != null) {
          final sub = await (select(subscriptions)
                ..where((s) => s.id.equals(recent.subscriptionId)))
              .getSingle();
          return ScanResult(ScanStatus.alreadyCheckedIn,
              member: member, subscription: sub);
        }

        // اشتراكات لسه فيها حصص وتاريخها مخلصش
        final usable = await (select(subscriptions)
              ..where((s) =>
                  s.memberId.equals(member.id) &
                  s.remainingSessions.isBiggerThanValue(0) &
                  s.endDate.isBiggerOrEqualValue(today))
              ..orderBy([(s) => OrderingTerm.asc(s.endDate)]))
            .get();

        if (usable.isEmpty) {
          return ScanResult(ScanStatus.needsRenewal, member: member);
        }

        final active =
            usable.where((s) => !s.startDate.isAfter(today)).firstOrNull;
        if (active == null) {
          return ScanResult(ScanStatus.notStarted,
              member: member, subscription: usable.first);
        }

        final updated = active.copyWith(
          remainingSessions: active.remainingSessions - 1,
        );
        await update(subscriptions).replace(updated);
        await into(attendance).insert(AttendanceCompanion.insert(
          memberId: member.id,
          subscriptionId: active.id,
          attendedAt: now,
        ));

        return ScanResult(ScanStatus.checkedIn,
            member: member, subscription: updated);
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
  }) =>
      transaction(() async {
        final existing = await findByCard(cardUid);
        final int memberId;

        if (existing == null) {
          memberId = await into(members).insert(MembersCompanion.insert(
            cardUid: cardUid,
            name: name,
            age: age,
            phone: phone,
          ));
        } else {
          memberId = existing.id;
          await update(members).replace(
            existing.copyWith(name: name, age: age, phone: phone),
          );
        }

        await into(subscriptions).insert(SubscriptionsCompanion.insert(
          memberId: memberId,
          paidPiasters: paidPiasters,
          totalSessions: sessions,
          remainingSessions: sessions,
          startDate: _dayOnly(start),
          endDate: _dayOnly(end),
        ));
      });
}
