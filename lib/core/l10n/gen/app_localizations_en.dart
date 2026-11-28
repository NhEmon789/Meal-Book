// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppL10nEn extends AppL10n {
  AppL10nEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Meal Book';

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

  @override
  String mealsCount(String count) {
    return '$count meals';
  }

  @override
  String get noMonthStarted => 'This month has not started yet';

  @override
  String get monthSettledNote =>
      'This month is settled, so it cannot be changed';

  @override
  String get errGeneric => 'Something went wrong, please try again';

  @override
  String get errNotAllowed => 'You are not allowed to do this';

  @override
  String get decrease => 'Decrease';

  @override
  String get increase => 'Increase';

  @override
  String get navAdmin => 'Setup';

  @override
  String get date => 'Date';

  @override
  String get buyer => 'Bought by';

  @override
  String get amount => 'Amount';

  @override
  String get items => 'Items';

  @override
  String get addBazar => 'Add bazar';

  @override
  String get editBazar => 'Edit bazar';

  @override
  String get noBazar => 'No bazar entries yet';

  @override
  String get bazarDeleted => 'Bazar entry deleted';

  @override
  String get invalidAmount => 'Enter a valid amount';

  @override
  String totalAmount(String amount) {
    return 'Total $amount';
  }

  @override
  String get noDuty => 'Nobody is on duty today';

  @override
  String get colMember => 'Member';

  @override
  String get colMeals => 'Meals';

  @override
  String get colCost => 'Cost';

  @override
  String get colSpent => 'Bazar';

  @override
  String get colNet => 'Balance';

  @override
  String get whoPaysWhom => 'Who pays whom';

  @override
  String payLine(String from, String to, String amount) {
    return '$from → $to: $amount';
  }

  @override
  String get noTransfers => 'Nobody has to pay anyone';

  @override
  String get share => 'Share';

  @override
  String shareTitle(String month) {
    return 'Hisab for $month';
  }

  @override
  String get settleMonth => 'Settle month';

  @override
  String get reopenMonth => 'Reopen month';

  @override
  String get settleConfirm =>
      'After settling, meals and bazar cannot be changed. Continue?';

  @override
  String get reopenConfirm => 'Reopen this month?';

  @override
  String get confirm => 'Confirm';

  @override
  String get close => 'Close';

  @override
  String get allMembers => 'Everyone';

  @override
  String get allTypes => 'All types';

  @override
  String get entityMeal => 'Meal';

  @override
  String get entityBazar => 'Bazar';

  @override
  String get entityDuty => 'Duty';

  @override
  String get entityMonth => 'Month';

  @override
  String get entityMember => 'Member';

  @override
  String get actionCreate => 'added';

  @override
  String get actionUpdate => 'changed';

  @override
  String get actionDelete => 'deleted';

  @override
  String get actionRestore => 'restored';

  @override
  String get before => 'Before';

  @override
  String get after => 'After';

  @override
  String get noHistory => 'No history yet';

  @override
  String get trashEmpty => 'Trash is empty';

  @override
  String get membersTitle => 'Members';

  @override
  String get adminBadge => 'Admin';

  @override
  String get adminOnly => 'Only the admin can change the setup';

  @override
  String get inviteCode => 'Invite code';

  @override
  String get copy => 'Copy';

  @override
  String get codeCopied => 'Code copied';

  @override
  String get newCode => 'New code';

  @override
  String get makeAdmin => 'Make admin';

  @override
  String get removeMember => 'Remove member';

  @override
  String get removeConfirm => 'Remove this member from the mess?';

  @override
  String get transferConfirm => 'Give the admin role to this member?';

  @override
  String get participants => 'Members this month';

  @override
  String get dutyTitle => 'Shopping duty';

  @override
  String get noDutySet => 'Duty has not been split';

  @override
  String get splitDuty => 'Re-split duty';

  @override
  String get swapHint => 'Tap two blocks to swap them';

  @override
  String rangeLine(String from, String to) {
    return 'Day $from to $to';
  }

  @override
  String daysCount(String count) {
    return '$count days';
  }

  @override
  String get startMonth => 'Start next month';

  @override
  String get viewDay => 'Day';

  @override
  String get viewSheet => 'Sheet';

  @override
  String get saveMeals => 'Save';

  @override
  String get dayTotalMeals => 'Total meals for this day';

  @override
  String get addGuestShort => '+ Guest';

  @override
  String guestsCount(String count) {
    return 'Guests $count';
  }

  @override
  String get mealsSaved => 'Meals saved';

  @override
  String get editMeal => 'Edit meal';

  @override
  String get sheetHint =>
      'Tap a cell to change meals. Tap a date to open that day.';

  @override
  String get mealEntry => 'Meal entry';

  @override
  String get monthRunning => 'Month running';

  @override
  String get monthSettledChip => 'Month settled';

  @override
  String get monthTotalBazar => 'Total bazar this month';

  @override
  String get rateRunning => 'Current rate';

  @override
  String get rateFinal => 'Final rate';

  @override
  String get perMeal => '/ meal';

  @override
  String get statMembers => 'Members';

  @override
  String get statDaysLeft => 'Left';

  @override
  String get todayBazarDuty => 'Today\'s bazar duty';

  @override
  String get hisabStatus => 'Balance status';

  @override
  String get whoGetsHow => 'Who gets how much';

  @override
  String get details => 'Details';

  @override
  String get willGetLabel => 'Gets';

  @override
  String get mustPayLabel => 'Owes';

  @override
  String get totalBazarLabel => 'Total bazar';

  @override
  String entriesCount(String count) {
    return '$count entries';
  }

  @override
  String lastEntry(String date) {
    return 'Latest: $date';
  }

  @override
  String boughtBy(String name) {
    return 'Bought by $name';
  }

  @override
  String get viewList => 'List';

  @override
  String get recentChanges => 'Recent changes';

  @override
  String eventsCount(String count) {
    return '$count events';
  }

  @override
  String get filterAll => 'All';

  @override
  String get filterTitle => 'Filter';

  @override
  String get filterWho => 'Changed by';

  @override
  String get filterOtherTypes => 'Other types';

  @override
  String get filterReset => 'Reset';

  @override
  String get filterApply => 'Apply';

  @override
  String get historyProtectedTitle => 'Every change is protected';

  @override
  String get historyProtectedBody => 'No one can edit or delete the history';

  @override
  String get guestLunch => 'Guest (lunch)';

  @override
  String get guestDinner => 'Guest (dinner)';

  @override
  String get dutyResplit => 'Duty was re-split';

  @override
  String get pickProducts => 'Pick items';

  @override
  String get searchProduct => 'Search items';

  @override
  String get noProductFound => 'Nothing found';

  @override
  String get pickDone => 'Done';

  @override
  String get settleUpTitle => 'Settle up easily';

  @override
  String get settleUpSub => 'Fewest transfers, everyone even';

  @override
  String pickDoneCount(String count) {
    return 'Done ($count)';
  }

  @override
  String get monthHisab => 'Month summary';

  @override
  String get ratePerMeal => 'Cost per meal';

  @override
  String get settleTitle => 'Here is how to settle up';

  @override
  String transfersCount(String count) {
    return 'Everyone is settled in $count transfers';
  }

  @override
  String get paymentNote =>
      'This is a guide, not a payment. Settle the money outside the app.';

  @override
  String get colMealCost => 'Meal cost';

  @override
  String get totalRow => 'Total';

  @override
  String get you => 'You';

  @override
  String roleAdminMess(String mess) {
    return 'Setup admin · $mess';
  }

  @override
  String roleMemberMess(String mess) {
    return 'Member · $mess';
  }

  @override
  String get personalPrefs => 'Personal preferences';

  @override
  String get darkTheme => 'Dark theme';

  @override
  String get messManagement => 'Mess management';

  @override
  String get membersAndInvite => 'Members and invite';

  @override
  String get dutyScreenTitle => 'Shopping duty';

  @override
  String get adminOnlyNote => 'For the setup admin only';

  @override
  String get ourMembers => 'Our members';

  @override
  String membersCount(String count) {
    return '$count members';
  }

  @override
  String get oneMessFamily => 'One mess, one family.';

  @override
  String get familyTagline => 'Everyone shares the account and the duty.';

  @override
  String get youAdmin => 'You · Setup admin';

  @override
  String get messMember => 'Mess member';

  @override
  String get inviteCodeTitle => 'Mess invite code';

  @override
  String get adminSetupNote =>
      'The admin only handles setup. Meals and money are equal for everyone.';

  @override
  String get viewDutyList => 'View duty list';

  @override
  String get todayDuty => 'Today\'s duty';

  @override
  String get dutyList => 'Duty list';

  @override
  String get adjustManually => 'Adjust manually';

  @override
  String get dutyNote =>
      'Duty is not a deposit. Your bazar spending is your contribution.';

  @override
  String get done => 'Done';

  @override
  String get editDuty => 'Change duty';

  @override
  String get addDuty => 'Add duty';

  @override
  String get dutyMember => 'Who shops';

  @override
  String get fromDate => 'From';

  @override
  String get toDate => 'To';

  @override
  String get dutyEditHint =>
      'Neighbouring blocks adjust automatically, so there are no gaps or overlaps.';

  @override
  String startMonthNamed(String month) {
    return 'Start $month';
  }

  @override
  String get nextMonthAlready => 'The next month is already started';
}
