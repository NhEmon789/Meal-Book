// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppL10nEn extends AppL10n {
  AppL10nEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Meal Manager';

  @override
  String get navHome => 'Home';

  @override
  String get navMeals => 'Meals';

  @override
  String get navBazar => 'Bazar';

  @override
  String get navHisab => 'Hisab';

  @override
  String get navHistory => 'History';

  @override
  String get bazarCost => 'Bazar cost';

  @override
  String get mealRate => 'Meal rate';

  @override
  String get totalMeals => 'Total meals';

  @override
  String get myMeals => 'My meals';

  @override
  String get myNet => 'My balance';

  @override
  String get guestMeal => 'Guest meal';

  @override
  String get lunch => 'Lunch';

  @override
  String get dinner => 'Dinner';

  @override
  String get history => 'History';

  @override
  String get trash => 'Trash';

  @override
  String get provisional => 'Ongoing (provisional)';

  @override
  String get finalRate => 'Final';

  @override
  String willGet(String amount) {
    return 'You get $amount';
  }

  @override
  String mustPay(String amount) {
    return 'You must pay $amount';
  }

  @override
  String get settledEven => 'All square';

  @override
  String get dutyToday => 'Shopping duty today';

  @override
  String get allPresent => 'Everyone present';

  @override
  String get today => 'Today';

  @override
  String get settings => 'Settings';

  @override
  String get language => 'Language';

  @override
  String get banglaDigits => 'Bangla digits (০-৯)';

  @override
  String get theme => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get restore => 'Restore';

  @override
  String get undo => 'Undo';
}
