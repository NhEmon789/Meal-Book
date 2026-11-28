// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Bengali Bangla (`bn`).
class AppL10nBn extends AppL10n {
  AppL10nBn([String locale = 'bn']) : super(locale);

  @override
  String get appTitle => 'Meal Book';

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

  @override
  String mealsCount(String count) {
    return '$count মিল';
  }

  @override
  String get noMonthStarted => 'এই মাসটি এখনো শুরু হয়নি';

  @override
  String get monthSettledNote =>
      'এই মাস সেটল করা হয়েছে, তাই পরিবর্তন করা যাবে না';

  @override
  String get errGeneric => 'কিছু একটা ভুল হয়েছে, আবার চেষ্টা করুন';

  @override
  String get errNotAllowed => 'এই কাজের অনুমতি নেই';

  @override
  String get decrease => 'কমান';

  @override
  String get increase => 'বাড়ান';

  @override
  String get navAdmin => 'সেটআপ';

  @override
  String get date => 'তারিখ';

  @override
  String get buyer => 'কে কিনেছেন';

  @override
  String get amount => 'টাকা';

  @override
  String get items => 'কী কী কেনা হয়েছে';

  @override
  String get addBazar => 'বাজার যোগ করুন';

  @override
  String get editBazar => 'বাজার এডিট';

  @override
  String get noBazar => 'এখনো কোনো বাজার নেই';

  @override
  String get bazarDeleted => 'বাজার মুছে ফেলা হয়েছে';

  @override
  String get invalidAmount => 'সঠিক টাকার পরিমাণ লিখুন';

  @override
  String totalAmount(String amount) {
    return 'মোট $amount';
  }

  @override
  String get noDuty => 'আজ কারও ডিউটি ঠিক করা নেই';

  @override
  String get colMember => 'সদস্য';

  @override
  String get colMeals => 'মিল';

  @override
  String get colCost => 'খরচ';

  @override
  String get colSpent => 'বাজার';

  @override
  String get colNet => 'হিসাব';

  @override
  String get whoPaysWhom => 'কে কাকে দেবেন';

  @override
  String payLine(String from, String to, String amount) {
    return '$from → $to: $amount';
  }

  @override
  String get noTransfers => 'কারও কিছু দেওয়ার নেই';

  @override
  String get share => 'শেয়ার';

  @override
  String shareTitle(String month) {
    return '$month মাসের হিসাব';
  }

  @override
  String get settleMonth => 'মাসের হিসাব চূড়ান্ত করুন';

  @override
  String get reopenMonth => 'মাস আবার খুলুন';

  @override
  String get settleConfirm =>
      'মাস সেটল করলে আর মিল বা বাজার বদলানো যাবে না। নিশ্চিত?';

  @override
  String get reopenConfirm => 'মাসটি আবার খুলতে চান?';

  @override
  String get confirm => 'নিশ্চিত করুন';

  @override
  String get close => 'বন্ধ করুন';

  @override
  String get allMembers => 'সবাই';

  @override
  String get allTypes => 'সব ধরন';

  @override
  String get entityMeal => 'মিল';

  @override
  String get entityBazar => 'বাজার';

  @override
  String get entityDuty => 'ডিউটি';

  @override
  String get entityMonth => 'মাস';

  @override
  String get entityMember => 'সদস্য';

  @override
  String get actionCreate => 'যোগ করেছেন';

  @override
  String get actionUpdate => 'বদলেছেন';

  @override
  String get actionDelete => 'মুছেছেন';

  @override
  String get actionRestore => 'ফিরিয়েছেন';

  @override
  String get before => 'আগে';

  @override
  String get after => 'পরে';

  @override
  String get noHistory => 'কোনো হিস্ট্রি নেই';

  @override
  String get trashEmpty => 'ট্র্যাশ খালি';

  @override
  String get membersTitle => 'সদস্য';

  @override
  String get adminBadge => 'অ্যাডমিন';

  @override
  String get adminOnly => 'সেটআপ শুধু অ্যাডমিন বদলাতে পারেন';

  @override
  String get inviteCode => 'ইনভাইট কোড';

  @override
  String get copy => 'কপি';

  @override
  String get codeCopied => 'কোড কপি হয়েছে';

  @override
  String get newCode => 'নতুন কোড';

  @override
  String get makeAdmin => 'অ্যাডমিন করুন';

  @override
  String get removeMember => 'সদস্য সরান';

  @override
  String get removeConfirm => 'এই সদস্যকে মেস থেকে সরাতে চান?';

  @override
  String get transferConfirm => 'অ্যাডমিনের দায়িত্ব এই সদস্যকে দিতে চান?';

  @override
  String get participants => 'এই মাসের সদস্য';

  @override
  String get dutyTitle => 'বাজারের ডিউটি';

  @override
  String get noDutySet => 'ডিউটি ভাগ করা হয়নি';

  @override
  String get splitDuty => 'ডিউটি আবার ভাগ করুন';

  @override
  String get swapHint => 'অদলবদল করতে দুটি ব্লকে ট্যাপ করুন';

  @override
  String rangeLine(String from, String to) {
    return '$from থেকে $to তারিখ';
  }

  @override
  String daysCount(String count) {
    return '$count দিন';
  }

  @override
  String get startMonth => 'পরের মাস শুরু করুন';

  @override
  String get viewDay => 'দিন';

  @override
  String get viewSheet => 'শিট';

  @override
  String get saveMeals => 'সংরক্ষণ করুন';

  @override
  String get dayTotalMeals => 'এই দিনের মোট মিল';

  @override
  String get addGuestShort => '+ অতিথি';

  @override
  String guestsCount(String count) {
    return 'অতিথি $count';
  }

  @override
  String get mealsSaved => 'মিল সংরক্ষণ হয়েছে';

  @override
  String get editMeal => 'মিল এডিট';

  @override
  String get sheetHint =>
      'ঘরে ট্যাপ করে মিল বদলান। তারিখে ট্যাপ করলে ওই দিনের ভিউ খুলবে।';

  @override
  String get mealEntry => 'মিল এন্ট্রি';

  @override
  String get monthRunning => 'মাস চলছে';

  @override
  String get monthSettledChip => 'মাস সেটল হয়েছে';

  @override
  String get monthTotalBazar => 'এই মাসের মোট বাজার';

  @override
  String get rateRunning => 'চলমান রেট';

  @override
  String get rateFinal => 'চূড়ান্ত রেট';

  @override
  String get perMeal => '/ মিল';

  @override
  String get statMembers => 'সদস্য';

  @override
  String get statDaysLeft => 'বাকি';

  @override
  String get todayBazarDuty => 'আজকের বাজারের দায়িত্ব';

  @override
  String get hisabStatus => 'হিসাবের অবস্থা';

  @override
  String get whoGetsHow => 'কার কত পাওনা';

  @override
  String get details => 'বিস্তারিত';

  @override
  String get willGetLabel => 'পাবেন';

  @override
  String get mustPayLabel => 'দিতে হবে';

  @override
  String get totalBazarLabel => 'মোট বাজার';

  @override
  String entriesCount(String count) {
    return '$countটি এন্ট্রি';
  }

  @override
  String lastEntry(String date) {
    return 'সর্বশেষ: $date';
  }

  @override
  String boughtBy(String name) {
    return '$name বাজার করেছেন';
  }

  @override
  String get viewList => 'তালিকা';

  @override
  String get recentChanges => 'সাম্প্রতিক পরিবর্তন';

  @override
  String eventsCount(String count) {
    return '$countটি ইভেন্ট';
  }

  @override
  String get filterAll => 'সব';

  @override
  String get filterTitle => 'ফিল্টার';

  @override
  String get filterWho => 'কার পরিবর্তন';

  @override
  String get filterOtherTypes => 'অন্যান্য ধরন';

  @override
  String get filterReset => 'মুছে ফেলুন';

  @override
  String get filterApply => 'প্রয়োগ করুন';

  @override
  String get historyProtectedTitle => 'প্রতিটি পরিবর্তন সুরক্ষিত';

  @override
  String get historyProtectedBody => 'কেউ হিস্ট্রি এডিট বা মুছতে পারে না';

  @override
  String get guestLunch => 'গেস্ট (দুপুর)';

  @override
  String get guestDinner => 'গেস্ট (রাত)';

  @override
  String get dutyResplit => 'ডিউটি আবার ভাগ হয়েছে';

  @override
  String get pickProducts => 'পণ্য বেছে নিন';

  @override
  String get searchProduct => 'পণ্য খুঁজুন';

  @override
  String get noProductFound => 'কিছু পাওয়া যায়নি';

  @override
  String get pickDone => 'হয়েছে';

  @override
  String get settleUpTitle => 'সহজে হিসাব মেলান';

  @override
  String get settleUpSub => 'কম লেনদেনে, সবার হিসাব সমান';

  @override
  String pickDoneCount(String count) {
    return 'হয়েছে ($count)';
  }

  @override
  String get monthHisab => 'মাসের হিসাব';

  @override
  String get ratePerMeal => 'প্রতি মিলের খরচ';

  @override
  String get settleTitle => 'এইভাবেই হিসাব সমান';

  @override
  String transfersCount(String count) {
    return '$countটি লেনদেনে সবার হিসাব শেষ';
  }

  @override
  String get paymentNote =>
      'এটি টাকা পাঠানোর নির্দেশনা, পেমেন্ট নয়। বাইরে টাকা মিটিয়ে নিন।';

  @override
  String get colMealCost => 'মিল খরচ';

  @override
  String get totalRow => 'মোট';

  @override
  String get you => 'আপনি';

  @override
  String roleAdminMess(String mess) {
    return 'সেটআপ অ্যাডমিন · $mess';
  }

  @override
  String roleMemberMess(String mess) {
    return 'সদস্য · $mess';
  }

  @override
  String get personalPrefs => 'ব্যক্তিগত পছন্দ';

  @override
  String get darkTheme => 'ডার্ক থিম';

  @override
  String get messManagement => 'মেস ব্যবস্থাপনা';

  @override
  String get membersAndInvite => 'সদস্য ও আমন্ত্রণ';

  @override
  String get dutyScreenTitle => 'বাজারের দায়িত্ব';

  @override
  String get adminOnlyNote => 'শুধু সেটআপ অ্যাডমিনের জন্য';

  @override
  String get ourMembers => 'আমাদের সদস্য';

  @override
  String membersCount(String count) {
    return '$count জন';
  }

  @override
  String get oneMessFamily => 'এক মেস, এক পরিবার।';

  @override
  String get familyTagline => 'হিসাব সবার, দায়িত্বও সবার।';

  @override
  String get youAdmin => 'আপনি · সেটআপ অ্যাডমিন';

  @override
  String get messMember => 'মেসের সদস্য';

  @override
  String get inviteCodeTitle => 'মেসের আমন্ত্রণ কোড';

  @override
  String get adminSetupNote =>
      'অ্যাডমিন শুধু সেটআপ সামলান। মিল ও বাজারের হিসাবে সবাই সমান।';

  @override
  String get viewDutyList => 'দায়িত্বের তালিকা দেখুন';

  @override
  String get todayDuty => 'আজকের দায়িত্ব';

  @override
  String get dutyList => 'দায়িত্বের তালিকা';

  @override
  String get adjustManually => 'ম্যানুয়ালি সমন্বয় করা';

  @override
  String get dutyNote => 'দায়িত্ব মানে জমা নয় — বাজারের খরচই আপনার অবদান।';

  @override
  String get done => 'শেষ';

  @override
  String get editDuty => 'দায়িত্ব বদলান';

  @override
  String get addDuty => 'দায়িত্ব যোগ করুন';

  @override
  String get dutyMember => 'কে বাজার করবেন';

  @override
  String get fromDate => 'শুরুর তারিখ';

  @override
  String get toDate => 'শেষ তারিখ';

  @override
  String get dutyEditHint =>
      'পাশের ব্লকের তারিখ নিজে ঠিক হয়ে যাবে, তাই ফাঁক বা ওভারল্যাপ হবে না।';

  @override
  String startMonthNamed(String month) {
    return '$month শুরু করুন';
  }

  @override
  String get nextMonthAlready => 'পরের মাস আগেই শুরু করা আছে';
}
