import 'package:flutter_test/flutter_test.dart';
import 'package:mealmanagement/data/models/app_user.dart';
import 'package:mealmanagement/data/models/bazar_entry.dart';
import 'package:mealmanagement/data/models/duty_block.dart';
import 'package:mealmanagement/data/models/history_entry.dart';
import 'package:mealmanagement/data/models/meal_day.dart';
import 'package:mealmanagement/data/models/member.dart';
import 'package:mealmanagement/data/models/mess.dart';
import 'package:mealmanagement/data/models/month_doc.dart';

void main() {
  test('MealEntry ও MealDay round-trip', () {
    final day = MealDay(
      date: '2026-10-05',
      entries: {
        'a': const MealEntry(l: 1, lg: 2, d: 1, dg: 0),
        'b': const MealEntry(d: 1),
      },
      lastHistoryId: 'h1',
    );
    final back = MealDay.fromMap('2026-10-05', day.toMap());
    expect(back.entries['a']!.total, 4);
    expect(back.entries['b']!.d, 1);
    expect(back.totalMeals, 5);
    expect(back.lastHistoryId, 'h1');
  });

  test('MealEntry: ফাঁকা বা null মান 0 ধরা হয়', () {
    final e = MealEntry.fromMap({'l': 1});
    expect(e.total, 1);
  });

  test('BazarEntry round-trip ও toLine', () {
    final b = BazarEntry(
      id: 'x1',
      date: '2026-10-05',
      buyerUid: 'sifat',
      amountPaisa: 184400,
      items: 'চাল, ডাল',
      createdBy: 'sifat',
      createdAt: DateTime.utc(2026, 10, 5, 10),
    );
    final back = BazarEntry.fromMap('x1', b.toMap());
    expect(back.amountPaisa, 184400);
    expect(back.items, 'চাল, ডাল');
    expect(back.deleted, isFalse);
    expect(back.createdAt, DateTime.utc(2026, 10, 5, 10));

    final del = b.copyWith(deleted: true, updatedBy: 'emon');
    expect(del.deleted, isTrue);
    expect(del.toLine().deleted, isTrue);
    expect(del.createdBy, 'sifat');
  });

  test('DutyBlock round-trip', () {
    final d = DutyBlock(
      uid: 'a',
      from: DateTime.utc(2026, 10, 1),
      to: DateTime.utc(2026, 10, 8),
    );
    expect(d.days, 8);
    expect(d.toMap()['from'], '2026-10-01');
    final back = DutyBlock.fromMap(d.toMap());
    expect(back.to, DateTime.utc(2026, 10, 8));
  });

  test('MonthDoc round-trip', () {
    final m = MonthDoc(
      id: '2026-10',
      startDate: DateTime.utc(2026, 10, 1),
      endDate: DateTime.utc(2026, 10, 31),
      participantUids: ['a', 'b'],
      dutyBlocks: [
        DutyBlock(
          uid: 'a',
          from: DateTime.utc(2026, 10, 1),
          to: DateTime.utc(2026, 10, 16),
        ),
      ],
      extraCharges: {'a': 5000},
    );
    final back = MonthDoc.fromMap('2026-10', m.toMap());
    expect(back.isOpen, isTrue);
    expect(back.participantUids, ['a', 'b']);
    expect(back.dutyBlocks.single.days, 16);
    expect(back.extraCharges['a'], 5000);

    final settled = m.copyWith(status: MonthStatus.settled);
    expect(MonthDoc.fromMap('2026-10', settled.toMap()).isOpen, isFalse);
  });

  test('HistoryEntry round-trip', () {
    final h = HistoryEntry(
      id: 'h1',
      ts: DateTime.utc(2026, 10, 5),
      actorUid: 'a',
      actorName: 'Sifat',
      action: HistoryAction.restore,
      entity: HistoryEntity.bazar,
      entityId: 'x1',
      monthId: '2026-10',
      before: {'deleted': true},
      after: {'deleted': false},
    );
    final back = HistoryEntry.fromMap('h1', h.toMap());
    expect(back.action, HistoryAction.restore);
    expect(back.entity, HistoryEntity.bazar);
    expect(back.before['deleted'], true);
    expect(back.after['deleted'], false);
  });

  test('Mess, Member, AppUser round-trip', () {
    final mess = Mess(
      id: 'm1',
      name: 'আমাদের মেস',
      adminUid: 'a',
      inviteCode: 'ABC123',
      memberUids: ['a', 'b'],
    );
    final mb = Mess.fromMap('m1', mess.toMap());
    expect(mb.memberUids.length, 2);
    expect(mb.inviteCode, 'ABC123');

    final mem = Member(uid: 'a', name: 'Sifat');
    expect(Member.fromMap('a', mem.toMap()).isActive, isTrue);

    final u = AppUser(uid: 'a', displayName: 'Sifat', email: 's@x.com');
    expect(AppUser.fromMap('a', u.toMap()).email, 's@x.com');
  });
}
