import '../../core/dates/app_dates.dart';
import '../models/meal_day.dart';
import '../models/month_doc.dart';
import '../repositories/actor.dart';
import 'memory_repositories.dart';
import '../../core/utils/duty_utils.dart';
/// Firebase আসার আগে UI চালানোর জন্য: এক মেস, ৫ সদস্য, চলতি মাস।
class DemoSession {
  const DemoSession(this.repos, this.messId, this.actor);
  final MemoryRepositories repos;
  final String messId;
  final Actor actor; // "আমি" (এখন সবসময় Sifat; Phase C-তে আসল লগইন হবে)
}

Future<DemoSession> createDemoSession() async {
  final repos = MemoryRepositories();
  const sifat = Actor('u_sifat', 'Sifat');
  const emon = Actor('u_emon', 'Emon');
  const shakil = Actor('u_shakil', 'Shakil');
  const bayezid = Actor('u_bayezid', 'Bayezid');
  const ariful = Actor('u_ariful', 'Ariful');

  final mess = await repos.mess.createMess(actor: sifat, name: 'আমাদের মেস');
  for (final a in [emon, shakil, bayezid, ariful]) {
    await repos.mess.joinWithCode(actor: a, code: mess.inviteCode);
  }

  final now = DateTime.now();
  final monthId = AppDates.monthId(now);
  await repos.month.startMonth(
    messId: mess.id,
    month: MonthDoc(
      id: monthId,
      startDate: DateTime.utc(now.year, now.month, 1),
      endDate: DateTime.utc(
        now.year,
        now.month,
        AppDates.daysInMonth(now.year, now.month),
      ),
      participantUids: [
        sifat,
        emon,
        shakil,
        bayezid,
        ariful,
      ].map((a) => a.uid).toList(),
    ),
    actor: sifat,
  );

  // আজকের আগের কয়েকটি দিনে নমুনা মিল (আজ খালি রাখা হয়েছে)
  for (var day = 1; day < now.day && day <= 5; day++) {
    final date = AppDates.dayId(DateTime(now.year, now.month, day));
    for (final a in [sifat, emon, shakil]) {
      await repos.meal.setMeal(
        messId: mess.id,
        monthId: monthId,
        date: date,
        memberUid: a.uid,
        entry: day == 2 && a.uid == emon.uid
            ? const MealEntry(l: 1, lg: 1, d: 1)
            : const MealEntry(l: 1, d: 1),
        actor: sifat,
      );
    }
  }
    // ডিউটি ভাগ (৫ জন)
  await repos.month.updateDuty(
    messId: mess.id,
    monthId: monthId,
    blocks: toBlocks(
      splitDuty(
        monthId: monthId,
        uids: [sifat, emon, shakil, bayezid, ariful].map((a) => a.uid).toList(),
      ),
    ),
    actor: sifat,
  );

  // নমুনা বাজার
  await repos.bazar.add(
    messId: mess.id,
    monthId: monthId,
    date: '$monthId-01',
    buyerUid: sifat.uid,
    amountPaisa: 120000,
    items: 'চাল, ডাল, তেল',
    actor: sifat,
  );
  await repos.bazar.add(
    messId: mess.id,
    monthId: monthId,
    date: '$monthId-02',
    buyerUid: emon.uid,
    amountPaisa: 64400,
    items: 'মাছ, সবজি',
    actor: emon,
  );
  return DemoSession(repos, mess.id, sifat);
}
