import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:irongym/core/database/database.dart';

void main() {
  late AppDatabase database;

  setUp(() => database = AppDatabase(NativeDatabase.memory()));
  tearDown(() => database.close());

  Future<void> subscribe({int sessions = 12}) {
    final now = DateTime.now();
    return database.saveSubscription(
      cardUid: '123',
      name: 'أحمد',
      age: 25,
      phone: '01000000000',
      paidPiasters: 30000,
      sessions: sessions,
      start: now,
      end: now.add(const Duration(days: 30)),
    );
  }

  test('الحصة الفردي بتدخل في التقرير بسعرها وقت البيع', () async {
    expect(await database.singleSessionPrice(), null);
    await database.setSingleSessionPrice(3000);
    await database.addSingleSession(3000);
    await database.setSingleSessionPrice(4000);
    expect(await database.singleSessionPrice(), 4000);

    final today = dayOnly(DateTime.now());
    final report = await database.periodReport(
      today,
      DateTime(today.year, today.month, today.day + 1),
    );
    expect(report.singleSessions, 1);
    expect(report.singleRevenue, 3000);
    expect(report.revenue, 3000);
    expect(report.subscriptions, 0);
  });

  test('أرشفة الحضور القديم ما بتغيرش التقرير', () async {
    await subscribe();
    await database.scanCard('123');
    final old = DateTime(2024, 3, 10, 18);
    await database
        .update(database.attendance)
        .write(AttendanceCompanion(attendedAt: Value(old)));

    expect(await database.archiveOldAttendance(':memory:'), 1);
    expect(await database.archiveOldAttendance(':memory:'), 0);
    expect(await database.select(database.attendance).get(), isEmpty);

    final report = await database.periodReport(
      DateTime(2024),
      DateTime(2025),
    );
    expect(report.attendance, 1);
    expect(report.days[dayOnly(old)]!.attendance, 1);
  });

  test('حذف عضو بيسيب الإيرادات ويفضي الكارت', () async {
    await subscribe();
    final member = await database.findByCard('123');
    await database.deleteMember(member!.id);

    expect(await database.watchMembers().first, isEmpty);
    expect((await database.scanCard('123')).status, ScanStatus.newCard);

    final today = dayOnly(DateTime.now());
    final report = await database.periodReport(
      today,
      DateTime(today.year, today.month, today.day + 1),
    );
    expect(report.revenue, 30000);
  });

  test('الحصة الفردي بتظهر في حضور النهارده', () async {
    await database.addSingleSession(3000);
    final today = await database.watchTodayCheckIns().first;
    expect(today.single.name, 'حصة فردية');
  });

  test('كارت جديد', () async {
    final result = await database.scanCard('123');
    expect(result.status, ScanStatus.newCard);
  });

  test('الضربة الأولى تخصم حصة والتانية ورا بعض ما تخصمش', () async {
    await subscribe();

    final first = await database.scanCard('123');
    expect(first.status, ScanStatus.checkedIn);
    expect(first.subscription!.remainingSessions, 11);

    final second = await database.scanCard('123');
    expect(second.status, ScanStatus.alreadyCheckedIn);
    expect(second.subscription!.remainingSessions, 11);
  });

  test('لما الحصص تخلص يطلب تجديد', () async {
    await subscribe(sessions: 1);
    await database.scanCard('123');
    // نمسح الحضور علشان نتخطى منع التكرار
    await database.delete(database.attendance).go();

    final result = await database.scanCard('123');
    expect(result.status, ScanStatus.needsRenewal);
  });

  test('المدة انتهت والحصص لسه موجودة', () async {
    final now = DateTime.now();
    await database.saveSubscription(
      cardUid: '123',
      name: 'أحمد',
      age: 25,
      phone: '01000000000',
      paidPiasters: 30000,
      sessions: 12,
      start: now.subtract(const Duration(days: 40)),
      end: now.subtract(const Duration(days: 1)),
    );

    final result = await database.scanCard('123');
    expect(result.status, ScanStatus.needsRenewal);
    expect(result.subscription!.remainingSessions, 12);

    // بعد التجديد يتخصم من الاشتراك الجديد
    await subscribe(sessions: 8);
    final after = await database.scanCard('123');
    expect(after.status, ScanStatus.checkedIn);
    expect(after.subscription!.remainingSessions, 7);
  });

  test('قايمة الأعضاء وتقرير السنة', () async {
    await subscribe();
    await database.scanCard('123');

    final members = await database.watchMembers().first;
    expect(members.length, 1);
    expect(members.first.subscriptions.length, 1);

    final today = dayOnly(DateTime.now());
    final report = await database.periodReport(
      today,
      DateTime(today.year, today.month, today.day + 1),
    );
    expect(report.revenue, 30000);
    expect(report.attendance, 1);
    expect(report.newMembers, 1);

    // يوم تاني مفيهوش حاجة
    final empty = await database.periodReport(
      DateTime(today.year - 1),
      DateTime(today.year - 1, 2),
    );
    expect(empty.revenue, 0);
  });

  test('خلال نفس الساعة يخصم تاني بس بالتأكيد', () async {
    await subscribe();
    await database.scanCard('123');

    final asked = await database.scanCard('123');
    expect(asked.status, ScanStatus.alreadyCheckedIn);
    expect(asked.lastCheckIn != null, true);

    final forced = await database.scanCard('123', force: true);
    expect(forced.status, ScanStatus.checkedIn);
    expect(forced.subscription!.remainingSessions, 10);
  });

  test('بعد أكتر من ساعة يخصم على طول', () async {
    await subscribe();
    await database.scanCard('123');
    // نرجّع وقت الحضور ساعة ودقيقة
    await database
        .update(database.attendance)
        .write(
          AttendanceCompanion(
            attendedAt: Value(
              DateTime.now().subtract(const Duration(minutes: 61)),
            ),
          ),
        );

    final result = await database.scanCard('123');
    expect(result.status, ScanStatus.checkedIn);
    expect(result.subscription!.remainingSessions, 10);
  });
}
