import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_bn.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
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
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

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
  /// In en, this message translates to:
  /// **'Ekota Somiti'**
  String get appTitle;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get phone;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @dashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get dashboard;

  /// No description provided for @members.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get members;

  /// No description provided for @savings.
  ///
  /// In en, this message translates to:
  /// **'Savings'**
  String get savings;

  /// No description provided for @loans.
  ///
  /// In en, this message translates to:
  /// **'Loans'**
  String get loans;

  /// No description provided for @collection.
  ///
  /// In en, this message translates to:
  /// **'Collection'**
  String get collection;

  /// No description provided for @settlement.
  ///
  /// In en, this message translates to:
  /// **'Settlement'**
  String get settlement;

  /// No description provided for @reports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get reports;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @submit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submit;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @amount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amount;

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @status.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get status;

  /// No description provided for @expected.
  ///
  /// In en, this message translates to:
  /// **'Expected'**
  String get expected;

  /// No description provided for @collected.
  ///
  /// In en, this message translates to:
  /// **'Collected'**
  String get collected;

  /// No description provided for @due.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get due;

  /// No description provided for @overdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get overdue;

  /// No description provided for @paid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get paid;

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @daily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get daily;

  /// No description provided for @weekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get weekly;

  /// No description provided for @monthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get monthly;

  /// No description provided for @welcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get welcome;

  /// No description provided for @noData.
  ///
  /// In en, this message translates to:
  /// **'No data found'**
  String get noData;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get error;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No description provided for @logoutConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to logout?'**
  String get logoutConfirm;

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Ekota'**
  String get appName;

  /// No description provided for @orgName.
  ///
  /// In en, this message translates to:
  /// **'Ekota Savings & Credit Cooperative Society'**
  String get orgName;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search member, account or phone...'**
  String get searchHint;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @chooseDate.
  ///
  /// In en, this message translates to:
  /// **'Choose Date'**
  String get chooseDate;

  /// No description provided for @actions.
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get actions;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navSavings.
  ///
  /// In en, this message translates to:
  /// **'Savings'**
  String get navSavings;

  /// No description provided for @navLoans.
  ///
  /// In en, this message translates to:
  /// **'Loans'**
  String get navLoans;

  /// No description provided for @navMembers.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get navMembers;

  /// No description provided for @navClosing.
  ///
  /// In en, this message translates to:
  /// **'Closing'**
  String get navClosing;

  /// No description provided for @fieldOfficer.
  ///
  /// In en, this message translates to:
  /// **'Field Officer'**
  String get fieldOfficer;

  /// No description provided for @mainMenu.
  ///
  /// In en, this message translates to:
  /// **'Main Menu'**
  String get mainMenu;

  /// No description provided for @memberList.
  ///
  /// In en, this message translates to:
  /// **'Member List'**
  String get memberList;

  /// No description provided for @collectionAndRecovery.
  ///
  /// In en, this message translates to:
  /// **'Collection & Recovery'**
  String get collectionAndRecovery;

  /// No description provided for @savingsCollection.
  ///
  /// In en, this message translates to:
  /// **'Savings Collection'**
  String get savingsCollection;

  /// No description provided for @loanCollection.
  ///
  /// In en, this message translates to:
  /// **'Loan Installment Collection'**
  String get loanCollection;

  /// No description provided for @collectionSheet.
  ///
  /// In en, this message translates to:
  /// **'Collection Sheet'**
  String get collectionSheet;

  /// No description provided for @collectionHistory.
  ///
  /// In en, this message translates to:
  /// **'Collection History & Report'**
  String get collectionHistory;

  /// No description provided for @cashSettlement.
  ///
  /// In en, this message translates to:
  /// **'Daily Cash Settlement'**
  String get cashSettlement;

  /// No description provided for @accountManagement.
  ///
  /// In en, this message translates to:
  /// **'Account & Loan Management'**
  String get accountManagement;

  /// No description provided for @savingsAccounts.
  ///
  /// In en, this message translates to:
  /// **'Savings Accounts'**
  String get savingsAccounts;

  /// No description provided for @activeLoans.
  ///
  /// In en, this message translates to:
  /// **'Active Loans List'**
  String get activeLoans;

  /// No description provided for @newLoanApplication.
  ///
  /// In en, this message translates to:
  /// **'New Loan Application'**
  String get newLoanApplication;

  /// No description provided for @onlineMode.
  ///
  /// In en, this message translates to:
  /// **'Online Mode'**
  String get onlineMode;

  /// No description provided for @offlineMode.
  ///
  /// In en, this message translates to:
  /// **'Offline Mode'**
  String get offlineMode;

  /// No description provided for @logoutConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Logout?'**
  String get logoutConfirmTitle;

  /// No description provided for @logoutConfirmMsg.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to log out of your account?'**
  String get logoutConfirmMsg;

  /// No description provided for @exitAppTitle.
  ///
  /// In en, this message translates to:
  /// **'Exit App?'**
  String get exitAppTitle;

  /// No description provided for @exitAppMsg.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to close Ekota app?'**
  String get exitAppMsg;

  /// No description provided for @exitApp.
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get exitApp;

  /// No description provided for @target.
  ///
  /// In en, this message translates to:
  /// **'Target'**
  String get target;

  /// No description provided for @balance.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get balance;

  /// No description provided for @outstanding.
  ///
  /// In en, this message translates to:
  /// **'Outstanding'**
  String get outstanding;

  /// No description provided for @installment.
  ///
  /// In en, this message translates to:
  /// **'Installment'**
  String get installment;

  /// No description provided for @dueToday.
  ///
  /// In en, this message translates to:
  /// **'Due Today'**
  String get dueToday;

  /// No description provided for @paidInFull.
  ///
  /// In en, this message translates to:
  /// **'Paid in Full'**
  String get paidInFull;

  /// No description provided for @collectDeposit.
  ///
  /// In en, this message translates to:
  /// **'Collect'**
  String get collectDeposit;

  /// No description provided for @collectInstallment.
  ///
  /// In en, this message translates to:
  /// **'Collect'**
  String get collectInstallment;

  /// No description provided for @addMore.
  ///
  /// In en, this message translates to:
  /// **'+ Add More'**
  String get addMore;

  /// No description provided for @submitAllDue.
  ///
  /// In en, this message translates to:
  /// **'Submit All Due'**
  String get submitAllDue;

  /// No description provided for @statusPaid.
  ///
  /// In en, this message translates to:
  /// **'PAID'**
  String get statusPaid;

  /// No description provided for @statusActive.
  ///
  /// In en, this message translates to:
  /// **'ACTIVE'**
  String get statusActive;

  /// No description provided for @statusPartial.
  ///
  /// In en, this message translates to:
  /// **'PARTIAL'**
  String get statusPartial;

  /// No description provided for @statusDue.
  ///
  /// In en, this message translates to:
  /// **'DUE'**
  String get statusDue;

  /// No description provided for @statusOverdue.
  ///
  /// In en, this message translates to:
  /// **'OVERDUE'**
  String get statusOverdue;

  /// No description provided for @statusPending.
  ///
  /// In en, this message translates to:
  /// **'PENDING'**
  String get statusPending;

  /// No description provided for @statusApproved.
  ///
  /// In en, this message translates to:
  /// **'APPROVED'**
  String get statusApproved;

  /// No description provided for @statusClosed.
  ///
  /// In en, this message translates to:
  /// **'CLOSED'**
  String get statusClosed;

  /// No description provided for @statusInactive.
  ///
  /// In en, this message translates to:
  /// **'INACTIVE'**
  String get statusInactive;

  /// No description provided for @statusCancelled.
  ///
  /// In en, this message translates to:
  /// **'CANCELLED'**
  String get statusCancelled;

  /// No description provided for @createMember.
  ///
  /// In en, this message translates to:
  /// **'Register Member'**
  String get createMember;

  /// No description provided for @createSavings.
  ///
  /// In en, this message translates to:
  /// **'Open Savings Account'**
  String get createSavings;

  /// No description provided for @createLoan.
  ///
  /// In en, this message translates to:
  /// **'Apply for Loan'**
  String get createLoan;

  /// No description provided for @newRegistration.
  ///
  /// In en, this message translates to:
  /// **'New Entry & Apply'**
  String get newRegistration;

  /// No description provided for @openSavingsAccount.
  ///
  /// In en, this message translates to:
  /// **'Open Savings Account'**
  String get openSavingsAccount;

  /// No description provided for @applyForLoan.
  ///
  /// In en, this message translates to:
  /// **'Apply for Loan'**
  String get applyForLoan;

  /// No description provided for @memberOnboarding.
  ///
  /// In en, this message translates to:
  /// **'Member Onboarding'**
  String get memberOnboarding;

  /// No description provided for @onboardingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Register a member and open their savings and loan accounts in one step'**
  String get onboardingSubtitle;

  /// No description provided for @createMemberAndAccounts.
  ///
  /// In en, this message translates to:
  /// **'Create Member & Accounts'**
  String get createMemberAndAccounts;

  /// No description provided for @alsoCreateLoan.
  ///
  /// In en, this message translates to:
  /// **'Also create a loan account'**
  String get alsoCreateLoan;

  /// No description provided for @repaymentSummary.
  ///
  /// In en, this message translates to:
  /// **'Repayment Summary'**
  String get repaymentSummary;

  /// No description provided for @todayActivities.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Activities'**
  String get todayActivities;

  /// No description provided for @todayLoanGiven.
  ///
  /// In en, this message translates to:
  /// **'Today Loan Given'**
  String get todayLoanGiven;

  /// No description provided for @todaySavingsWithdraw.
  ///
  /// In en, this message translates to:
  /// **'Today Savings Withdraw'**
  String get todaySavingsWithdraw;

  /// No description provided for @thisMonthPerformance.
  ///
  /// In en, this message translates to:
  /// **'This Month\'s Summary'**
  String get thisMonthPerformance;

  /// No description provided for @monthLoanGiven.
  ///
  /// In en, this message translates to:
  /// **'Month Loan Given'**
  String get monthLoanGiven;

  /// No description provided for @monthLoanCollection.
  ///
  /// In en, this message translates to:
  /// **'Month Loan Collection'**
  String get monthLoanCollection;

  /// No description provided for @monthSavings.
  ///
  /// In en, this message translates to:
  /// **'Month Savings'**
  String get monthSavings;

  /// No description provided for @monthWithdraw.
  ///
  /// In en, this message translates to:
  /// **'Month Withdraw'**
  String get monthWithdraw;

  /// No description provided for @netSavingsGrowth.
  ///
  /// In en, this message translates to:
  /// **'Net Savings Growth'**
  String get netSavingsGrowth;

  /// No description provided for @totalSavingsBalance.
  ///
  /// In en, this message translates to:
  /// **'Total Savings Balance'**
  String get totalSavingsBalance;

  /// No description provided for @totalLoanOutstanding.
  ///
  /// In en, this message translates to:
  /// **'Total Loan Outstanding'**
  String get totalLoanOutstanding;

  /// No description provided for @activeLoansCount.
  ///
  /// In en, this message translates to:
  /// **'Active Borrowers'**
  String get activeLoansCount;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @bangla.
  ///
  /// In en, this message translates to:
  /// **'বাংলা'**
  String get bangla;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @amountGuardTitle.
  ///
  /// In en, this message translates to:
  /// **'Check the amount'**
  String get amountGuardTitle;

  /// No description provided for @amountGuardEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit amount'**
  String get amountGuardEdit;

  /// No description provided for @amountGuardConfirm.
  ///
  /// In en, this message translates to:
  /// **'Yes, submit'**
  String get amountGuardConfirm;

  /// No description provided for @amountGuardMessage.
  ///
  /// In en, this message translates to:
  /// **'You entered {entered}, which is much more than the expected {expected}. Are you sure?'**
  String amountGuardMessage(Object entered, Object expected);

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get tryAgain;

  /// No description provided for @statusReceived.
  ///
  /// In en, this message translates to:
  /// **'RECEIVED'**
  String get statusReceived;

  /// No description provided for @statusWrittenOff.
  ///
  /// In en, this message translates to:
  /// **'WRITTEN OFF'**
  String get statusWrittenOff;

  /// No description provided for @statusSubmitted.
  ///
  /// In en, this message translates to:
  /// **'SUBMITTED'**
  String get statusSubmitted;

  /// No description provided for @connectionIssue.
  ///
  /// In en, this message translates to:
  /// **'Connection Problem'**
  String get connectionIssue;

  /// No description provided for @failedToLoadData.
  ///
  /// In en, this message translates to:
  /// **'Failed to Load Data'**
  String get failedToLoadData;

  /// No description provided for @allInOne.
  ///
  /// In en, this message translates to:
  /// **'All-in-1'**
  String get allInOne;

  /// No description provided for @langShort.
  ///
  /// In en, this message translates to:
  /// **'EN'**
  String get langShort;

  /// No description provided for @portalSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Field Officer & Microfinance Portal'**
  String get portalSubtitle;

  /// No description provided for @phoneOrEmail.
  ///
  /// In en, this message translates to:
  /// **'Phone Number or Email'**
  String get phoneOrEmail;

  /// No description provided for @phoneHint.
  ///
  /// In en, this message translates to:
  /// **'017XXXXXXXX'**
  String get phoneHint;

  /// No description provided for @phoneRequired.
  ///
  /// In en, this message translates to:
  /// **'Phone number is required'**
  String get phoneRequired;

  /// No description provided for @passwordRequired.
  ///
  /// In en, this message translates to:
  /// **'Password is required'**
  String get passwordRequired;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signIn;

  /// No description provided for @weeklyTrend.
  ///
  /// In en, this message translates to:
  /// **'Weekly Trend'**
  String get weeklyTrend;

  /// No description provided for @failedToLoadDashboard.
  ///
  /// In en, this message translates to:
  /// **'Failed to load dashboard'**
  String get failedToLoadDashboard;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['bn', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'bn':
      return AppLocalizationsBn();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
