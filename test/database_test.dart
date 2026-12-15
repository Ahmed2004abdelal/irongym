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
