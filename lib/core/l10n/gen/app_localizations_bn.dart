// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Bengali Bangla (`bn`).
class AppL10nBn extends AppL10n {
  AppL10nBn([String locale = 'bn']) : super(locale);

  @override
  String get appTitle => 'মিল ম্যানেজার';

  @override
  String get navHome => 'হোম';

  @override
  String get navMeals => 'মিল';

  @override
  String get navBazar => 'বাজার';

  @override
  String get navHisab => 'হিসাব';

  @override
  String get navHistory => 'হিস্ট্রি';

  @override
  String get bazarCost => 'বাজার খরচ';

  @override
  String get mealRate => 'মিল রেট';

  @override
  String get totalMeals => 'মোট মিল';

  @override
  String get myMeals => 'আমার মিল';

  @override
  String get myNet => 'আমার হিসাব';

  @override
  String get guestMeal => 'গেস্ট মিল';

  @override
  String get lunch => 'দুপুর';

  @override
  String get dinner => 'রাত';

  @override
  String get history => 'হিস্ট্রি';

  @override
  String get trash => 'ট্র্যাশ';

  @override
  String get provisional => 'চলমান (provisional)';

  @override
  String get finalRate => 'চূড়ান্ত';

  @override
  String willGet(String amount) {
    return 'পাবেন $amount';
  }

  @override
  String mustPay(String amount) {
    return 'দিতে হবে $amount';
  }

  @override
  String get settledEven => 'হিসাব সমান';

  @override
  String get dutyToday => 'আজ বাজারের দায়িত্বে';

  @override
  String get allPresent => 'সবাই উপস্থিত';

  @override
  String get today => 'আজ';

  @override
  String get settings => 'সেটিংস';

  @override
  String get language => 'ভাষা';

  @override
  String get banglaDigits => 'বাংলা সংখ্যা (০-৯)';

  @override
  String get theme => 'থিম';

  @override
  String get themeSystem => 'সিস্টেম';

  @override
  String get themeLight => 'লাইট';

  @override
  String get themeDark => 'ডার্ক';

  @override
  String get save => 'সেভ';

  @override
  String get cancel => 'বাতিল';

  @override
  String get delete => 'মুছুন';

  @override
  String get restore => 'ফিরিয়ে আনুন';

  @override
  String get undo => 'আবার ফিরান';
}
