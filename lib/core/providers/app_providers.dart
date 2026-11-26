import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/bazar_entry.dart';
import '../../data/models/history_entry.dart';
import '../../data/models/mess.dart';
import '../../data/repositories/bazar_repository.dart';
import '../../data/repositories/history_repository.dart';
import '../../data/memory/demo_seed.dart';
import '../../data/models/meal_day.dart';
import '../../data/models/member.dart';
import '../../data/models/month_doc.dart';
import '../../data/repositories/actor.dart';
import '../../data/repositories/meal_repository.dart';
import '../../data/repositories/mess_repository.dart';
import '../../data/repositories/month_repository.dart';
import '../dates/app_dates.dart';

/// main() বা টেস্টে override করতে হয়। Phase C-তে এটা আসল সেশন দিয়ে বদলাবে।
final demoSessionProvider = Provider<DemoSession>(
  (ref) => throw UnimplementedError('demoSessionProvider must be overridden'),
);

final messIdProvider = Provider<String>(
  (ref) => ref.watch(demoSessionProvider).messId,
);
final actorProvider = Provider<Actor>(
  (ref) => ref.watch(demoSessionProvider).actor,
);

final mealRepositoryProvider = Provider<MealRepository>(
  (ref) => ref.watch(demoSessionProvider).repos.meal,
);
final monthRepositoryProvider = Provider<MonthRepository>(
  (ref) => ref.watch(demoSessionProvider).repos.month,
);
final messRepositoryProvider = Provider<MessRepository>(
  (ref) => ref.watch(demoSessionProvider).repos.mess,
);

class SelectedMonthNotifier extends Notifier<String> {
  @override
  String build() => AppDates.monthId(DateTime.now());
  void select(String monthId) => state = monthId;
}

final selectedMonthIdProvider = NotifierProvider<SelectedMonthNotifier, String>(
  SelectedMonthNotifier.new,
);

final monthsProvider = StreamProvider<List<MonthDoc>>(
  (ref) =>
      ref.watch(monthRepositoryProvider).watchMonths(ref.watch(messIdProvider)),
);

final selectedMonthProvider = StreamProvider<MonthDoc?>(
  (ref) => ref
      .watch(monthRepositoryProvider)
      .watchMonth(
        ref.watch(messIdProvider),
        ref.watch(selectedMonthIdProvider),
      ),
);

final membersProvider = StreamProvider<List<Member>>(
  (ref) =>
      ref.watch(messRepositoryProvider).watchMembers(ref.watch(messIdProvider)),
);

final monthMealsProvider = StreamProvider<List<MealDay>>(
  (ref) => ref
      .watch(mealRepositoryProvider)
      .watchMonthMeals(
        ref.watch(messIdProvider),
        ref.watch(selectedMonthIdProvider),
      ),
);
final bazarRepositoryProvider = Provider<BazarRepository>(
  (ref) => ref.watch(demoSessionProvider).repos.bazar,
);
final historyRepositoryProvider = Provider<HistoryRepository>(
  (ref) => ref.watch(demoSessionProvider).repos.history,
);

final monthBazarProvider = StreamProvider<List<BazarEntry>>(
  (ref) => ref
      .watch(bazarRepositoryProvider)
      .watchBazar(
        ref.watch(messIdProvider),
        ref.watch(selectedMonthIdProvider),
      ),
);

final historyProvider = StreamProvider<List<HistoryEntry>>(
  (ref) => ref
      .watch(historyRepositoryProvider)
      .watchHistory(ref.watch(messIdProvider)),
);

final messProvider = StreamProvider<Mess?>(
  (ref) =>
      ref.watch(messRepositoryProvider).watchMess(ref.watch(messIdProvider)),
);

final isAdminProvider = Provider<bool>((ref) {
  final m = ref.watch(messProvider).value;
  return m != null && m.adminUid == ref.watch(actorProvider).uid;
});
