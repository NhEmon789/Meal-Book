import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_bn.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppL10n
/// returned by `AppL10n.of(context)`.
///
/// Applications need to include `AppL10n.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppL10n.localizationsDelegates,
///   supportedLocales: AppL10n.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppL10n.supportedLocales
/// property.
abstract class AppL10n {
  AppL10n(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppL10n of(BuildContext context) {
    return Localizations.of<AppL10n>(context, AppL10n)!;
  }

  static const LocalizationsDelegate<AppL10n> delegate = _AppL10nDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('bn'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In bn, this message translates to:
  /// **'Meal Book'**
  String get appTitle;

  /// No description provided for @navHome.
  ///
  /// In bn, this message translates to:
  /// **'হোম'**
  String get navHome;

  /// No description provided for @navMeals.
  ///
  /// In bn, this message translates to:
  /// **'মিল'**
  String get navMeals;

  /// No description provided for @navBazar.
  ///
  /// In bn, this message translates to:
  /// **'বাজার'**
  String get navBazar;

  /// No description provided for @navHisab.
  ///
  /// In bn, this message translates to:
  /// **'হিসাব'**
  String get navHisab;

  /// No description provided for @navHistory.
  ///
  /// In bn, this message translates to:
  /// **'হিস্ট্রি'**
  String get navHistory;

  /// No description provided for @bazarCost.
  ///
  /// In bn, this message translates to:
  /// **'বাজার খরচ'**
  String get bazarCost;

  /// No description provided for @mealRate.
  ///
  /// In bn, this message translates to:
  /// **'মিল রেট'**
  String get mealRate;

  /// No description provided for @totalMeals.
  ///
  /// In bn, this message translates to:
  /// **'মোট মিল'**
  String get totalMeals;

  /// No description provided for @myMeals.
  ///
  /// In bn, this message translates to:
  /// **'আমার মিল'**
  String get myMeals;

  /// No description provided for @myNet.
  ///
  /// In bn, this message translates to:
  /// **'আমার হিসাব'**
  String get myNet;

  /// No description provided for @guestMeal.
  ///
  /// In bn, this message translates to:
  /// **'গেস্ট মিল'**
  String get guestMeal;

  /// No description provided for @lunch.
  ///
  /// In bn, this message translates to:
  /// **'দুপুর'**
  String get lunch;

  /// No description provided for @dinner.
  ///
  /// In bn, this message translates to:
  /// **'রাত'**
  String get dinner;

  /// No description provided for @history.
  ///
  /// In bn, this message translates to:
  /// **'হিস্ট্রি'**
  String get history;

  /// No description provided for @trash.
  ///
  /// In bn, this message translates to:
  /// **'ট্র্যাশ'**
  String get trash;

  /// No description provided for @provisional.
  ///
  /// In bn, this message translates to:
  /// **'চলমান (provisional)'**
  String get provisional;

  /// No description provided for @finalRate.
  ///
  /// In bn, this message translates to:
  /// **'চূড়ান্ত'**
  String get finalRate;

  /// No description provided for @willGet.
  ///
  /// In bn, this message translates to:
  /// **'পাবেন {amount}'**
  String willGet(String amount);

  /// No description provided for @mustPay.
  ///
  /// In bn, this message translates to:
  /// **'দিতে হবে {amount}'**
  String mustPay(String amount);

  /// No description provided for @settledEven.
  ///
  /// In bn, this message translates to:
  /// **'হিসাব সমান'**
  String get settledEven;

  /// No description provided for @dutyToday.
  ///
  /// In bn, this message translates to:
  /// **'আজ বাজারের দায়িত্বে'**
  String get dutyToday;

  /// No description provided for @allPresent.
  ///
  /// In bn, this message translates to:
  /// **'সবাই উপস্থিত'**
  String get allPresent;

  /// No description provided for @today.
  ///
  /// In bn, this message translates to:
  /// **'আজ'**
  String get today;

  /// No description provided for @settings.
  ///
  /// In bn, this message translates to:
  /// **'সেটিংস'**
  String get settings;

  /// No description provided for @language.
  ///
  /// In bn, this message translates to:
  /// **'ভাষা'**
  String get language;

  /// No description provided for @banglaDigits.
  ///
  /// In bn, this message translates to:
  /// **'বাংলা সংখ্যা (০-৯)'**
  String get banglaDigits;

  /// No description provided for @theme.
  ///
  /// In bn, this message translates to:
  /// **'থিম'**
  String get theme;

  /// No description provided for @themeSystem.
  ///
  /// In bn, this message translates to:
  /// **'সিস্টেম'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In bn, this message translates to:
  /// **'লাইট'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In bn, this message translates to:
  /// **'ডার্ক'**
  String get themeDark;

  /// No description provided for @save.
  ///
  /// In bn, this message translates to:
  /// **'সেভ'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In bn, this message translates to:
  /// **'বাতিল'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In bn, this message translates to:
  /// **'মুছুন'**
  String get delete;

  /// No description provided for @restore.
  ///
  /// In bn, this message translates to:
  /// **'ফিরিয়ে আনুন'**
  String get restore;

  /// No description provided for @undo.
  ///
  /// In bn, this message translates to:
  /// **'আবার ফিরান'**
  String get undo;

  /// No description provided for @mealsCount.
  ///
  /// In bn, this message translates to:
  /// **'{count} মিল'**
  String mealsCount(String count);

  /// No description provided for @noMonthStarted.
  ///
  /// In bn, this message translates to:
  /// **'এই মাসটি এখনো শুরু হয়নি'**
  String get noMonthStarted;

  /// No description provided for @monthSettledNote.
  ///
  /// In bn, this message translates to:
  /// **'এই মাস সেটল করা হয়েছে, তাই পরিবর্তন করা যাবে না'**
  String get monthSettledNote;

  /// No description provided for @errGeneric.
  ///
  /// In bn, this message translates to:
  /// **'কিছু একটা ভুল হয়েছে, আবার চেষ্টা করুন'**
  String get errGeneric;

  /// No description provided for @errNotAllowed.
  ///
  /// In bn, this message translates to:
  /// **'এই কাজের অনুমতি নেই'**
  String get errNotAllowed;

  /// No description provided for @decrease.
  ///
  /// In bn, this message translates to:
  /// **'কমান'**
  String get decrease;

  /// No description provided for @increase.
  ///
  /// In bn, this message translates to:
  /// **'বাড়ান'**
  String get increase;

  /// No description provided for @navAdmin.
  ///
  /// In bn, this message translates to:
  /// **'সেটআপ'**
  String get navAdmin;

  /// No description provided for @date.
  ///
  /// In bn, this message translates to:
  /// **'তারিখ'**
  String get date;

  /// No description provided for @buyer.
  ///
  /// In bn, this message translates to:
  /// **'কে কিনেছেন'**
  String get buyer;

  /// No description provided for @amount.
  ///
  /// In bn, this message translates to:
  /// **'টাকা'**
  String get amount;

  /// No description provided for @items.
  ///
  /// In bn, this message translates to:
  /// **'কী কী কেনা হয়েছে'**
  String get items;

  /// No description provided for @addBazar.
  ///
  /// In bn, this message translates to:
  /// **'বাজার যোগ করুন'**
  String get addBazar;

  /// No description provided for @editBazar.
  ///
  /// In bn, this message translates to:
  /// **'বাজার এডিট'**
  String get editBazar;

  /// No description provided for @noBazar.
  ///
  /// In bn, this message translates to:
  /// **'এখনো কোনো বাজার নেই'**
  String get noBazar;

  /// No description provided for @bazarDeleted.
  ///
  /// In bn, this message translates to:
  /// **'বাজার মুছে ফেলা হয়েছে'**
  String get bazarDeleted;

  /// No description provided for @invalidAmount.
  ///
  /// In bn, this message translates to:
  /// **'সঠিক টাকার পরিমাণ লিখুন'**
  String get invalidAmount;

  /// No description provided for @totalAmount.
  ///
  /// In bn, this message translates to:
  /// **'মোট {amount}'**
  String totalAmount(String amount);

  /// No description provided for @noDuty.
  ///
  /// In bn, this message translates to:
  /// **'আজ কারও ডিউটি ঠিক করা নেই'**
  String get noDuty;

  /// No description provided for @colMember.
  ///
  /// In bn, this message translates to:
  /// **'সদস্য'**
  String get colMember;

  /// No description provided for @colMeals.
  ///
  /// In bn, this message translates to:
  /// **'মিল'**
  String get colMeals;

  /// No description provided for @colCost.
  ///
  /// In bn, this message translates to:
  /// **'খরচ'**
  String get colCost;

  /// No description provided for @colSpent.
  ///
  /// In bn, this message translates to:
  /// **'বাজার'**
  String get colSpent;

  /// No description provided for @colNet.
  ///
  /// In bn, this message translates to:
  /// **'হিসাব'**
  String get colNet;

  /// No description provided for @whoPaysWhom.
  ///
  /// In bn, this message translates to:
  /// **'কে কাকে দেবেন'**
  String get whoPaysWhom;

  /// No description provided for @payLine.
  ///
  /// In bn, this message translates to:
  /// **'{from} → {to}: {amount}'**
  String payLine(String from, String to, String amount);

  /// No description provided for @noTransfers.
  ///
  /// In bn, this message translates to:
  /// **'কারও কিছু দেওয়ার নেই'**
  String get noTransfers;

  /// No description provided for @share.
  ///
  /// In bn, this message translates to:
  /// **'শেয়ার'**
  String get share;

  /// No description provided for @shareTitle.
  ///
  /// In bn, this message translates to:
  /// **'{month} মাসের হিসাব'**
  String shareTitle(String month);

  /// No description provided for @settleMonth.
  ///
  /// In bn, this message translates to:
  /// **'মাসের হিসাব চূড়ান্ত করুন'**
  String get settleMonth;

  /// No description provided for @reopenMonth.
  ///
  /// In bn, this message translates to:
  /// **'মাস আবার খুলুন'**
  String get reopenMonth;

  /// No description provided for @settleConfirm.
  ///
  /// In bn, this message translates to:
  /// **'মাস সেটল করলে আর মিল বা বাজার বদলানো যাবে না। নিশ্চিত?'**
  String get settleConfirm;

  /// No description provided for @reopenConfirm.
  ///
  /// In bn, this message translates to:
  /// **'মাসটি আবার খুলতে চান?'**
  String get reopenConfirm;

  /// No description provided for @confirm.
  ///
  /// In bn, this message translates to:
  /// **'নিশ্চিত করুন'**
  String get confirm;

  /// No description provided for @close.
  ///
  /// In bn, this message translates to:
  /// **'বন্ধ করুন'**
  String get close;

  /// No description provided for @allMembers.
  ///
  /// In bn, this message translates to:
  /// **'সবাই'**
  String get allMembers;

  /// No description provided for @allTypes.
  ///
  /// In bn, this message translates to:
  /// **'সব ধরন'**
  String get allTypes;

  /// No description provided for @entityMeal.
  ///
  /// In bn, this message translates to:
  /// **'মিল'**
  String get entityMeal;

  /// No description provided for @entityBazar.
  ///
  /// In bn, this message translates to:
  /// **'বাজার'**
  String get entityBazar;

  /// No description provided for @entityDuty.
  ///
  /// In bn, this message translates to:
  /// **'ডিউটি'**
  String get entityDuty;

  /// No description provided for @entityMonth.
  ///
  /// In bn, this message translates to:
  /// **'মাস'**
  String get entityMonth;

  /// No description provided for @entityMember.
  ///
  /// In bn, this message translates to:
  /// **'সদস্য'**
  String get entityMember;

  /// No description provided for @actionCreate.
  ///
  /// In bn, this message translates to:
  /// **'যোগ করেছেন'**
  String get actionCreate;

  /// No description provided for @actionUpdate.
  ///
  /// In bn, this message translates to:
  /// **'বদলেছেন'**
  String get actionUpdate;

  /// No description provided for @actionDelete.
  ///
  /// In bn, this message translates to:
  /// **'মুছেছেন'**
  String get actionDelete;

  /// No description provided for @actionRestore.
  ///
  /// In bn, this message translates to:
  /// **'ফিরিয়েছেন'**
  String get actionRestore;

  /// No description provided for @before.
  ///
  /// In bn, this message translates to:
  /// **'আগে'**
  String get before;

  /// No description provided for @after.
  ///
  /// In bn, this message translates to:
  /// **'পরে'**
  String get after;

  /// No description provided for @noHistory.
  ///
  /// In bn, this message translates to:
  /// **'কোনো হিস্ট্রি নেই'**
  String get noHistory;

  /// No description provided for @trashEmpty.
  ///
  /// In bn, this message translates to:
  /// **'ট্র্যাশ খালি'**
  String get trashEmpty;

  /// No description provided for @membersTitle.
  ///
  /// In bn, this message translates to:
  /// **'সদস্য'**
  String get membersTitle;

  /// No description provided for @adminBadge.
  ///
  /// In bn, this message translates to:
  /// **'অ্যাডমিন'**
  String get adminBadge;

  /// No description provided for @adminOnly.
  ///
  /// In bn, this message translates to:
  /// **'সেটআপ শুধু অ্যাডমিন বদলাতে পারেন'**
  String get adminOnly;

  /// No description provided for @inviteCode.
  ///
  /// In bn, this message translates to:
  /// **'ইনভাইট কোড'**
  String get inviteCode;

  /// No description provided for @copy.
  ///
  /// In bn, this message translates to:
  /// **'কপি'**
  String get copy;

  /// No description provided for @codeCopied.
  ///
  /// In bn, this message translates to:
  /// **'কোড কপি হয়েছে'**
  String get codeCopied;

  /// No description provided for @newCode.
  ///
  /// In bn, this message translates to:
  /// **'নতুন কোড'**
  String get newCode;

  /// No description provided for @makeAdmin.
  ///
  /// In bn, this message translates to:
  /// **'অ্যাডমিন করুন'**
  String get makeAdmin;

  /// No description provided for @removeMember.
  ///
  /// In bn, this message translates to:
  /// **'সদস্য সরান'**
  String get removeMember;

  /// No description provided for @removeConfirm.
  ///
  /// In bn, this message translates to:
  /// **'এই সদস্যকে মেস থেকে সরাতে চান?'**
  String get removeConfirm;

  /// No description provided for @transferConfirm.
  ///
  /// In bn, this message translates to:
  /// **'অ্যাডমিনের দায়িত্ব এই সদস্যকে দিতে চান?'**
  String get transferConfirm;

  /// No description provided for @participants.
  ///
  /// In bn, this message translates to:
  /// **'এই মাসের সদস্য'**
  String get participants;

  /// No description provided for @dutyTitle.
  ///
  /// In bn, this message translates to:
  /// **'বাজারের ডিউটি'**
  String get dutyTitle;

  /// No description provided for @noDutySet.
  ///
  /// In bn, this message translates to:
  /// **'ডিউটি ভাগ করা হয়নি'**
  String get noDutySet;

  /// No description provided for @splitDuty.
  ///
  /// In bn, this message translates to:
  /// **'ডিউটি আবার ভাগ করুন'**
  String get splitDuty;

  /// No description provided for @swapHint.
  ///
  /// In bn, this message translates to:
  /// **'অদলবদল করতে দুটি ব্লকে ট্যাপ করুন'**
  String get swapHint;

  /// No description provided for @rangeLine.
  ///
  /// In bn, this message translates to:
  /// **'{from} থেকে {to} তারিখ'**
  String rangeLine(String from, String to);

  /// No description provided for @daysCount.
  ///
  /// In bn, this message translates to:
  /// **'{count} দিন'**
  String daysCount(String count);

  /// No description provided for @startMonth.
  ///
  /// In bn, this message translates to:
  /// **'পরের মাস শুরু করুন'**
  String get startMonth;

  /// No description provided for @viewDay.
  ///
  /// In bn, this message translates to:
  /// **'দিন'**
  String get viewDay;

  /// No description provided for @viewSheet.
  ///
  /// In bn, this message translates to:
  /// **'শিট'**
  String get viewSheet;

  /// No description provided for @saveMeals.
  ///
  /// In bn, this message translates to:
  /// **'সংরক্ষণ করুন'**
  String get saveMeals;

  /// No description provided for @dayTotalMeals.
  ///
  /// In bn, this message translates to:
  /// **'এই দিনের মোট মিল'**
  String get dayTotalMeals;

  /// No description provided for @addGuestShort.
  ///
  /// In bn, this message translates to:
  /// **'+ অতিথি'**
  String get addGuestShort;

  /// No description provided for @guestsCount.
  ///
  /// In bn, this message translates to:
  /// **'অতিথি {count}'**
  String guestsCount(String count);

  /// No description provided for @mealsSaved.
  ///
  /// In bn, this message translates to:
  /// **'মিল সংরক্ষণ হয়েছে'**
  String get mealsSaved;

  /// No description provided for @editMeal.
  ///
  /// In bn, this message translates to:
  /// **'মিল এডিট'**
  String get editMeal;

  /// No description provided for @sheetHint.
  ///
  /// In bn, this message translates to:
  /// **'ঘরে ট্যাপ করে মিল বদলান। তারিখে ট্যাপ করলে ওই দিনের ভিউ খুলবে।'**
  String get sheetHint;

  /// No description provided for @mealEntry.
  ///
  /// In bn, this message translates to:
  /// **'মিল এন্ট্রি'**
  String get mealEntry;

  /// No description provided for @monthRunning.
  ///
  /// In bn, this message translates to:
  /// **'মাস চলছে'**
  String get monthRunning;

  /// No description provided for @monthSettledChip.
  ///
  /// In bn, this message translates to:
  /// **'মাস সেটল হয়েছে'**
  String get monthSettledChip;

  /// No description provided for @monthTotalBazar.
  ///
  /// In bn, this message translates to:
  /// **'এই মাসের মোট বাজার'**
  String get monthTotalBazar;

  /// No description provided for @rateRunning.
  ///
  /// In bn, this message translates to:
  /// **'চলমান রেট'**
  String get rateRunning;

  /// No description provided for @rateFinal.
  ///
  /// In bn, this message translates to:
  /// **'চূড়ান্ত রেট'**
  String get rateFinal;

  /// No description provided for @perMeal.
  ///
  /// In bn, this message translates to:
  /// **'/ মিল'**
  String get perMeal;

  /// No description provided for @statMembers.
  ///
  /// In bn, this message translates to:
  /// **'সদস্য'**
  String get statMembers;

  /// No description provided for @statDaysLeft.
  ///
  /// In bn, this message translates to:
  /// **'বাকি'**
  String get statDaysLeft;

  /// No description provided for @todayBazarDuty.
  ///
  /// In bn, this message translates to:
  /// **'আজকের বাজারের দায়িত্ব'**
  String get todayBazarDuty;

  /// No description provided for @hisabStatus.
  ///
  /// In bn, this message translates to:
  /// **'হিসাবের অবস্থা'**
  String get hisabStatus;

  /// No description provided for @whoGetsHow.
  ///
  /// In bn, this message translates to:
  /// **'কার কত পাওনা'**
  String get whoGetsHow;

  /// No description provided for @details.
  ///
  /// In bn, this message translates to:
  /// **'বিস্তারিত'**
  String get details;

  /// No description provided for @willGetLabel.
  ///
  /// In bn, this message translates to:
  /// **'পাবেন'**
  String get willGetLabel;

  /// No description provided for @mustPayLabel.
  ///
  /// In bn, this message translates to:
  /// **'দিতে হবে'**
  String get mustPayLabel;

  /// No description provided for @totalBazarLabel.
  ///
  /// In bn, this message translates to:
  /// **'মোট বাজার'**
  String get totalBazarLabel;

  /// No description provided for @entriesCount.
  ///
  /// In bn, this message translates to:
  /// **'{count}টি এন্ট্রি'**
  String entriesCount(String count);

  /// No description provided for @lastEntry.
  ///
  /// In bn, this message translates to:
  /// **'সর্বশেষ: {date}'**
  String lastEntry(String date);

  /// No description provided for @boughtBy.
  ///
  /// In bn, this message translates to:
  /// **'{name} বাজার করেছেন'**
  String boughtBy(String name);

  /// No description provided for @viewList.
  ///
  /// In bn, this message translates to:
  /// **'তালিকা'**
  String get viewList;

  /// No description provided for @recentChanges.
  ///
  /// In bn, this message translates to:
  /// **'সাম্প্রতিক পরিবর্তন'**
  String get recentChanges;

  /// No description provided for @eventsCount.
  ///
  /// In bn, this message translates to:
  /// **'{count}টি ইভেন্ট'**
  String eventsCount(String count);

  /// No description provided for @filterAll.
  ///
  /// In bn, this message translates to:
  /// **'সব'**
  String get filterAll;

  /// No description provided for @filterTitle.
  ///
  /// In bn, this message translates to:
  /// **'ফিল্টার'**
  String get filterTitle;

  /// No description provided for @filterWho.
  ///
  /// In bn, this message translates to:
  /// **'কার পরিবর্তন'**
  String get filterWho;

  /// No description provided for @filterOtherTypes.
  ///
  /// In bn, this message translates to:
  /// **'অন্যান্য ধরন'**
  String get filterOtherTypes;

  /// No description provided for @filterReset.
  ///
  /// In bn, this message translates to:
  /// **'মুছে ফেলুন'**
  String get filterReset;

  /// No description provided for @filterApply.
  ///
  /// In bn, this message translates to:
  /// **'প্রয়োগ করুন'**
  String get filterApply;

  /// No description provided for @historyProtectedTitle.
  ///
  /// In bn, this message translates to:
  /// **'প্রতিটি পরিবর্তন সুরক্ষিত'**
  String get historyProtectedTitle;

  /// No description provided for @historyProtectedBody.
  ///
  /// In bn, this message translates to:
  /// **'কেউ হিস্ট্রি এডিট বা মুছতে পারে না'**
  String get historyProtectedBody;

  /// No description provided for @guestLunch.
  ///
  /// In bn, this message translates to:
  /// **'গেস্ট (দুপুর)'**
  String get guestLunch;

  /// No description provided for @guestDinner.
  ///
  /// In bn, this message translates to:
  /// **'গেস্ট (রাত)'**
  String get guestDinner;

  /// No description provided for @dutyResplit.
  ///
  /// In bn, this message translates to:
  /// **'ডিউটি আবার ভাগ হয়েছে'**
  String get dutyResplit;

  /// No description provided for @pickProducts.
  ///
  /// In bn, this message translates to:
  /// **'পণ্য বেছে নিন'**
  String get pickProducts;

  /// No description provided for @searchProduct.
  ///
  /// In bn, this message translates to:
  /// **'পণ্য খুঁজুন'**
  String get searchProduct;

  /// No description provided for @noProductFound.
  ///
  /// In bn, this message translates to:
  /// **'কিছু পাওয়া যায়নি'**
  String get noProductFound;

  /// No description provided for @pickDone.
  ///
  /// In bn, this message translates to:
  /// **'হয়েছে'**
  String get pickDone;

  /// No description provided for @settleUpTitle.
  ///
  /// In bn, this message translates to:
  /// **'সহজে হিসাব মেলান'**
  String get settleUpTitle;

  /// No description provided for @settleUpSub.
  ///
  /// In bn, this message translates to:
  /// **'কম লেনদেনে, সবার হিসাব সমান'**
  String get settleUpSub;

  /// No description provided for @pickDoneCount.
  ///
  /// In bn, this message translates to:
  /// **'হয়েছে ({count})'**
  String pickDoneCount(String count);

  /// No description provided for @monthHisab.
  ///
  /// In bn, this message translates to:
  /// **'মাসের হিসাব'**
  String get monthHisab;

  /// No description provided for @ratePerMeal.
  ///
  /// In bn, this message translates to:
  /// **'প্রতি মিলের খরচ'**
  String get ratePerMeal;

  /// No description provided for @settleTitle.
  ///
  /// In bn, this message translates to:
  /// **'এইভাবেই হিসাব সমান'**
  String get settleTitle;

  /// No description provided for @transfersCount.
  ///
  /// In bn, this message translates to:
  /// **'{count}টি লেনদেনে সবার হিসাব শেষ'**
  String transfersCount(String count);

  /// No description provided for @paymentNote.
  ///
  /// In bn, this message translates to:
  /// **'এটি টাকা পাঠানোর নির্দেশনা, পেমেন্ট নয়। বাইরে টাকা মিটিয়ে নিন।'**
  String get paymentNote;

  /// No description provided for @colMealCost.
  ///
  /// In bn, this message translates to:
  /// **'মিল খরচ'**
  String get colMealCost;

  /// No description provided for @totalRow.
  ///
  /// In bn, this message translates to:
  /// **'মোট'**
  String get totalRow;

  /// No description provided for @you.
  ///
  /// In bn, this message translates to:
  /// **'আপনি'**
  String get you;

  /// No description provided for @roleAdminMess.
  ///
  /// In bn, this message translates to:
  /// **'সেটআপ অ্যাডমিন · {mess}'**
  String roleAdminMess(String mess);

  /// No description provided for @roleMemberMess.
  ///
  /// In bn, this message translates to:
  /// **'সদস্য · {mess}'**
  String roleMemberMess(String mess);

  /// No description provided for @personalPrefs.
  ///
  /// In bn, this message translates to:
  /// **'ব্যক্তিগত পছন্দ'**
  String get personalPrefs;

  /// No description provided for @darkTheme.
  ///
  /// In bn, this message translates to:
  /// **'ডার্ক থিম'**
  String get darkTheme;

  /// No description provided for @messManagement.
  ///
  /// In bn, this message translates to:
  /// **'মেস ব্যবস্থাপনা'**
  String get messManagement;

  /// No description provided for @membersAndInvite.
  ///
  /// In bn, this message translates to:
  /// **'সদস্য ও আমন্ত্রণ'**
  String get membersAndInvite;

  /// No description provided for @dutyScreenTitle.
  ///
  /// In bn, this message translates to:
  /// **'বাজারের দায়িত্ব'**
  String get dutyScreenTitle;

  /// No description provided for @adminOnlyNote.
  ///
  /// In bn, this message translates to:
  /// **'শুধু সেটআপ অ্যাডমিনের জন্য'**
  String get adminOnlyNote;

  /// No description provided for @ourMembers.
  ///
  /// In bn, this message translates to:
  /// **'আমাদের সদস্য'**
  String get ourMembers;

  /// No description provided for @membersCount.
  ///
  /// In bn, this message translates to:
  /// **'{count} জন'**
  String membersCount(String count);

  /// No description provided for @oneMessFamily.
  ///
  /// In bn, this message translates to:
  /// **'এক মেস, এক পরিবার।'**
  String get oneMessFamily;

  /// No description provided for @familyTagline.
  ///
  /// In bn, this message translates to:
  /// **'হিসাব সবার, দায়িত্বও সবার।'**
  String get familyTagline;

  /// No description provided for @youAdmin.
  ///
  /// In bn, this message translates to:
  /// **'আপনি · সেটআপ অ্যাডমিন'**
  String get youAdmin;

  /// No description provided for @messMember.
  ///
  /// In bn, this message translates to:
  /// **'মেসের সদস্য'**
  String get messMember;

  /// No description provided for @inviteCodeTitle.
  ///
  /// In bn, this message translates to:
  /// **'মেসের আমন্ত্রণ কোড'**
  String get inviteCodeTitle;

  /// No description provided for @adminSetupNote.
  ///
  /// In bn, this message translates to:
  /// **'অ্যাডমিন শুধু সেটআপ সামলান। মিল ও বাজারের হিসাবে সবাই সমান।'**
  String get adminSetupNote;

  /// No description provided for @viewDutyList.
  ///
  /// In bn, this message translates to:
  /// **'দায়িত্বের তালিকা দেখুন'**
  String get viewDutyList;

  /// No description provided for @todayDuty.
  ///
  /// In bn, this message translates to:
  /// **'আজকের দায়িত্ব'**
  String get todayDuty;

  /// No description provided for @dutyList.
  ///
  /// In bn, this message translates to:
  /// **'দায়িত্বের তালিকা'**
  String get dutyList;

  /// No description provided for @adjustManually.
  ///
  /// In bn, this message translates to:
  /// **'ম্যানুয়ালি সমন্বয় করা'**
  String get adjustManually;

  /// No description provided for @dutyNote.
  ///
  /// In bn, this message translates to:
  /// **'দায়িত্ব মানে জমা নয় — বাজারের খরচই আপনার অবদান।'**
  String get dutyNote;

  /// No description provided for @done.
  ///
  /// In bn, this message translates to:
  /// **'শেষ'**
  String get done;

  /// No description provided for @editDuty.
  ///
  /// In bn, this message translates to:
  /// **'দায়িত্ব বদলান'**
  String get editDuty;

  /// No description provided for @addDuty.
  ///
  /// In bn, this message translates to:
  /// **'দায়িত্ব যোগ করুন'**
  String get addDuty;

  /// No description provided for @dutyMember.
  ///
  /// In bn, this message translates to:
  /// **'কে বাজার করবেন'**
  String get dutyMember;

  /// No description provided for @fromDate.
  ///
  /// In bn, this message translates to:
  /// **'শুরুর তারিখ'**
  String get fromDate;

  /// No description provided for @toDate.
  ///
  /// In bn, this message translates to:
  /// **'শেষ তারিখ'**
  String get toDate;

  /// No description provided for @dutyEditHint.
  ///
  /// In bn, this message translates to:
  /// **'পাশের ব্লকের তারিখ নিজে ঠিক হয়ে যাবে, তাই ফাঁক বা ওভারল্যাপ হবে না।'**
  String get dutyEditHint;

  /// No description provided for @startMonthNamed.
  ///
  /// In bn, this message translates to:
  /// **'{month} শুরু করুন'**
  String startMonthNamed(String month);

  /// No description provided for @nextMonthAlready.
  ///
  /// In bn, this message translates to:
  /// **'পরের মাস আগেই শুরু করা আছে'**
  String get nextMonthAlready;
}

class _AppL10nDelegate extends LocalizationsDelegate<AppL10n> {
  const _AppL10nDelegate();

  @override
  Future<AppL10n> load(Locale locale) {
    return SynchronousFuture<AppL10n>(lookupAppL10n(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['bn', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppL10nDelegate old) => false;
}

AppL10n lookupAppL10n(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'bn':
      return AppL10nBn();
    case 'en':
      return AppL10nEn();
  }

  throw FlutterError(
    'AppL10n.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
