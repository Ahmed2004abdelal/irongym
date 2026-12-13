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
}
