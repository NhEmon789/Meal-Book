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
  /// **'মিল ম্যানেজার'**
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
