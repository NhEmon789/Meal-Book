import '../models/meal_day.dart';
import 'actor.dart';

abstract interface class MealRepository {
  /// মাসের সব দিনের ডকুমেন্ট (তারিখ অনুযায়ী)
  Stream<List<MealDay>> watchMonthMeals(String messId, String monthId);

  /// একজন সদস্যের একদিনের মিল সেট করে
  Future<void> setMeal({
    required String messId,
    required String monthId,
    required String date, // yyyy-MM-dd
    required String memberUid,
    required MealEntry entry,
    required Actor actor,
  });

  /// "সবাই উপস্থিত": সবার l=1, d=1 (গেস্ট অপরিবর্তিত)
  Future<void> setAllPresent({
    required String messId,
    required String monthId,
    required String date,
    required List<String> uids,
    required Actor actor,
  });
}
