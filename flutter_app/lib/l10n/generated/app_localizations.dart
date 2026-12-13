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
  /// **'Loan List'**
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

  /// No description provided for @collectionHistory2.
  ///
  /// In en, this message translates to:
  /// **'Collection History'**
  String get collectionHistory2;

  /// No description provided for @menu.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get menu;

  /// No description provided for @loadingCollectionLogs.
  ///
  /// In en, this message translates to:
  /// **'Loading collection logs...'**
  String get loadingCollectionLogs;

  /// No description provided for @allCollections.
  ///
  /// In en, this message translates to:
  /// **'All Collections'**
  String get allCollections;

  /// No description provided for @savings2.
  ///
  /// In en, this message translates to:
  /// **'Savings'**
  String get savings2;

  /// No description provided for @loans2.
  ///
  /// In en, this message translates to:
  /// **'Loans'**
  String get loans2;

  /// No description provided for @from.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get from;

  /// No description provided for @to.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get to;

  /// No description provided for @today2.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today2;

  /// No description provided for @n7Days.
  ///
  /// In en, this message translates to:
  /// **'7 Days'**
  String get n7Days;

  /// No description provided for @n30Days.
  ///
  /// In en, this message translates to:
  /// **'30 Days'**
  String get n30Days;

  /// No description provided for @n90Days.
  ///
  /// In en, this message translates to:
  /// **'90 Days'**
  String get n90Days;

  /// No description provided for @savingsCollectionsLength.
  ///
  /// In en, this message translates to:
  /// **'Savings Collections ({length})'**
  String savingsCollectionsLength(Object length);

  /// No description provided for @loanInstallmentsLength.
  ///
  /// In en, this message translates to:
  /// **'Loan Installments ({length})'**
  String loanInstallmentsLength(Object length);

  /// No description provided for @noCollectionRecordsFoundForThe.
  ///
  /// In en, this message translates to:
  /// **'No collection records found for the selected date & filter.'**
  String get noCollectionRecordsFoundForThe;

  /// No description provided for @totalCollection.
  ///
  /// In en, this message translates to:
  /// **'Total Collection'**
  String get totalCollection;

  /// No description provided for @countTransactions.
  ///
  /// In en, this message translates to:
  /// **'{count} transactions'**
  String countTransactions(Object count);

  /// No description provided for @savingsTotal.
  ///
  /// In en, this message translates to:
  /// **'Savings Total'**
  String get savingsTotal;

  /// No description provided for @loansTotal.
  ///
  /// In en, this message translates to:
  /// **'Loans Total'**
  String get loansTotal;

  /// No description provided for @member.
  ///
  /// In en, this message translates to:
  /// **'Member'**
  String get member;

  /// No description provided for @txnNoTxnno.
  ///
  /// In en, this message translates to:
  /// **'Txn No: {txnNo}'**
  String txnNoTxnno(Object txnNo);

  /// No description provided for @cash.
  ///
  /// In en, this message translates to:
  /// **'CASH'**
  String get cash;

  /// No description provided for @pleaseEnterAValidInstallmentAmount.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid installment amount'**
  String get pleaseEnterAValidInstallmentAmount;

  /// No description provided for @savedOfflineValue.
  ///
  /// In en, this message translates to:
  /// **'Saved offline ({value})'**
  String savedOfflineValue(Object value);

  /// No description provided for @repaymentRecordedValue.
  ///
  /// In en, this message translates to:
  /// **'Repayment recorded: {value}'**
  String repaymentRecordedValue(Object value);

  /// No description provided for @freqtitleLoanCollection.
  ///
  /// In en, this message translates to:
  /// **'{freqTitle} Loan Collection'**
  String freqtitleLoanCollection(Object freqTitle);

  /// No description provided for @loadingLoanCollectionList.
  ///
  /// In en, this message translates to:
  /// **'Loading loan collection list...'**
  String get loadingLoanCollectionList;

  /// No description provided for @today3.
  ///
  /// In en, this message translates to:
  /// **'TODAY'**
  String get today3;

  /// No description provided for @noMonthlyLoanInstallmentsScheduledFor.
  ///
  /// In en, this message translates to:
  /// **'No monthly loan installments scheduled for this month'**
  String get noMonthlyLoanInstallmentsScheduledFor;

  /// No description provided for @noLoanInstallmentsScheduledForCollection.
  ///
  /// In en, this message translates to:
  /// **'No loan installments scheduled for collection on this date'**
  String get noLoanInstallmentsScheduledForCollection;

  /// No description provided for @noLoansMatchYourFilter.
  ///
  /// In en, this message translates to:
  /// **'No loans match your filter'**
  String get noLoansMatchYourFilter;

  /// No description provided for @thisMonth.
  ///
  /// In en, this message translates to:
  /// **'This Month'**
  String get thisMonth;

  /// No description provided for @collected2.
  ///
  /// In en, this message translates to:
  /// **'Collected'**
  String get collected2;

  /// No description provided for @overdue2.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get overdue2;

  /// No description provided for @paidcountTotalcountCollectedValue.
  ///
  /// In en, this message translates to:
  /// **'{paidCount}/{totalCount} Collected ({value}%)'**
  String paidcountTotalcountCollectedValue(
    Object paidCount,
    Object totalCount,
    Object value,
  );

  /// No description provided for @searchMemberLoanNumberPhone.
  ///
  /// In en, this message translates to:
  /// **'Search member, loan number, phone...'**
  String get searchMemberLoanNumberPhone;

  /// No description provided for @allTotal.
  ///
  /// In en, this message translates to:
  /// **'All ({total})'**
  String allTotal(Object total);

  /// No description provided for @dueDue.
  ///
  /// In en, this message translates to:
  /// **'Due ({due})'**
  String dueDue(Object due);

  /// No description provided for @collectedPaid.
  ///
  /// In en, this message translates to:
  /// **'Collected ({paid})'**
  String collectedPaid(Object paid);

  /// No description provided for @overdueOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue ({overdue})'**
  String overdueOverdue(Object overdue);

  /// No description provided for @dueToday2.
  ///
  /// In en, this message translates to:
  /// **'Due Today'**
  String get dueToday2;

  /// No description provided for @pastOverdueValue.
  ///
  /// In en, this message translates to:
  /// **'Past Overdue: {value}'**
  String pastOverdueValue(Object value);

  /// No description provided for @collectedValuePaidInFull.
  ///
  /// In en, this message translates to:
  /// **'Collected {value} • Paid in Full'**
  String collectedValuePaidInFull(Object value);

  /// No description provided for @pleaseEnterAValidAmount.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid amount'**
  String get pleaseEnterAValidAmount;

  /// No description provided for @depositRecordedValue.
  ///
  /// In en, this message translates to:
  /// **'Deposit recorded: {value}'**
  String depositRecordedValue(Object value);

  /// No description provided for @freqtitleSavingsCollection.
  ///
  /// In en, this message translates to:
  /// **'{freqTitle} Savings Collection'**
  String freqtitleSavingsCollection(Object freqTitle);

  /// No description provided for @loadingSavingsCollectionList.
  ///
  /// In en, this message translates to:
  /// **'Loading savings collection list...'**
  String get loadingSavingsCollectionList;

  /// No description provided for @noSavingsScheduledForCollectionOn.
  ///
  /// In en, this message translates to:
  /// **'No savings scheduled for collection on this date'**
  String get noSavingsScheduledForCollectionOn;

  /// No description provided for @noMembersMatchYourFilter.
  ///
  /// In en, this message translates to:
  /// **'No members match your filter'**
  String get noMembersMatchYourFilter;

  /// No description provided for @dueToday3.
  ///
  /// In en, this message translates to:
  /// **'Due Today'**
  String get dueToday3;

  /// No description provided for @paidcountTotalcountPaidValue.
  ///
  /// In en, this message translates to:
  /// **'{paidCount}/{totalCount} Paid ({value}%)'**
  String paidcountTotalcountPaidValue(
    Object paidCount,
    Object totalCount,
    Object value,
  );

  /// No description provided for @collectedValuePaidInFull2.
  ///
  /// In en, this message translates to:
  /// **'Collected {value} • Paid in Full'**
  String collectedValuePaidInFull2(Object value);

  /// No description provided for @fieldOfficer2.
  ///
  /// In en, this message translates to:
  /// **'Field Officer'**
  String get fieldOfficer2;

  /// No description provided for @changeLanguage.
  ///
  /// In en, this message translates to:
  /// **'Change Language'**
  String get changeLanguage;

  /// No description provided for @newRegistrationApply.
  ///
  /// In en, this message translates to:
  /// **'New Registration & Apply'**
  String get newRegistrationApply;

  /// No description provided for @allInOne2.
  ///
  /// In en, this message translates to:
  /// **'All-in-One'**
  String get allInOne2;

  /// No description provided for @registerMemberOpenAccountsIn1.
  ///
  /// In en, this message translates to:
  /// **'Register member & open accounts in 1-step'**
  String get registerMemberOpenAccountsIn1;

  /// No description provided for @newMember.
  ///
  /// In en, this message translates to:
  /// **'New Member'**
  String get newMember;

  /// No description provided for @register.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get register;

  /// No description provided for @openSavings.
  ///
  /// In en, this message translates to:
  /// **'Open Savings'**
  String get openSavings;

  /// No description provided for @newAccount.
  ///
  /// In en, this message translates to:
  /// **'New Account'**
  String get newAccount;

  /// No description provided for @applyLoan.
  ///
  /// In en, this message translates to:
  /// **'Apply Loan'**
  String get applyLoan;

  /// No description provided for @application.
  ///
  /// In en, this message translates to:
  /// **'Application'**
  String get application;

  /// No description provided for @collectionHub.
  ///
  /// In en, this message translates to:
  /// **'Collection Hub'**
  String get collectionHub;

  /// No description provided for @history.
  ///
  /// In en, this message translates to:
  /// **'History ›'**
  String get history;

  /// No description provided for @collectDeposit2.
  ///
  /// In en, this message translates to:
  /// **'Collect deposit'**
  String get collectDeposit2;

  /// No description provided for @loanCollection2.
  ///
  /// In en, this message translates to:
  /// **'Loan Collection'**
  String get loanCollection2;

  /// No description provided for @collectInstallment2.
  ///
  /// In en, this message translates to:
  /// **'Collect installment'**
  String get collectInstallment2;

  /// No description provided for @bulkCenterEntry.
  ///
  /// In en, this message translates to:
  /// **'Bulk center entry'**
  String get bulkCenterEntry;

  /// No description provided for @cashSettlement2.
  ///
  /// In en, this message translates to:
  /// **'Cash Settlement'**
  String get cashSettlement2;

  /// No description provided for @depositVaultCash.
  ///
  /// In en, this message translates to:
  /// **'Deposit vault cash'**
  String get depositVaultCash;

  /// No description provided for @todaySActivities.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Activities'**
  String get todaySActivities;

  /// No description provided for @today4.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today4;

  /// No description provided for @loanGiven.
  ///
  /// In en, this message translates to:
  /// **'Loan Given'**
  String get loanGiven;

  /// No description provided for @disbursed.
  ///
  /// In en, this message translates to:
  /// **'Disbursed'**
  String get disbursed;

  /// No description provided for @loanCollection3.
  ///
  /// In en, this message translates to:
  /// **'Loan Collection'**
  String get loanCollection3;

  /// No description provided for @repayment.
  ///
  /// In en, this message translates to:
  /// **'Repayment'**
  String get repayment;

  /// No description provided for @savingsDeposit.
  ///
  /// In en, this message translates to:
  /// **'Savings Deposit'**
  String get savingsDeposit;

  /// No description provided for @deposit.
  ///
  /// In en, this message translates to:
  /// **'Deposit'**
  String get deposit;

  /// No description provided for @savingsWithdraw.
  ///
  /// In en, this message translates to:
  /// **'Savings Withdraw'**
  String get savingsWithdraw;

  /// No description provided for @withdrawal.
  ///
  /// In en, this message translates to:
  /// **'Withdrawal'**
  String get withdrawal;

  /// No description provided for @thisMonthSSummary.
  ///
  /// In en, this message translates to:
  /// **'This Month\'s Summary'**
  String get thisMonthSSummary;

  /// No description provided for @monthToDate.
  ///
  /// In en, this message translates to:
  /// **'Month-to-Date'**
  String get monthToDate;

  /// No description provided for @monthLoanGiven2.
  ///
  /// In en, this message translates to:
  /// **'Month Loan Given'**
  String get monthLoanGiven2;

  /// No description provided for @disbursedMtd.
  ///
  /// In en, this message translates to:
  /// **'Disbursed MTD'**
  String get disbursedMtd;

  /// No description provided for @monthLoanRepaid.
  ///
  /// In en, this message translates to:
  /// **'Month Loan Repaid'**
  String get monthLoanRepaid;

  /// No description provided for @repaidMtd.
  ///
  /// In en, this message translates to:
  /// **'Repaid MTD'**
  String get repaidMtd;

  /// No description provided for @monthSavings2.
  ///
  /// In en, this message translates to:
  /// **'Month Savings'**
  String get monthSavings2;

  /// No description provided for @savingsMtd.
  ///
  /// In en, this message translates to:
  /// **'Savings MTD'**
  String get savingsMtd;

  /// No description provided for @monthWithdraw2.
  ///
  /// In en, this message translates to:
  /// **'Month Withdraw'**
  String get monthWithdraw2;

  /// No description provided for @withdrawnMtd.
  ///
  /// In en, this message translates to:
  /// **'Withdrawn MTD'**
  String get withdrawnMtd;

  /// No description provided for @netSavingsGrowthMtd.
  ///
  /// In en, this message translates to:
  /// **'Net Savings Growth (MTD)'**
  String get netSavingsGrowthMtd;

  /// No description provided for @depositsWithdrawalsNetGain.
  ///
  /// In en, this message translates to:
  /// **'Deposits - Withdrawals = Net Gain'**
  String get depositsWithdrawalsNetGain;

  /// No description provided for @portfolioOverview.
  ///
  /// In en, this message translates to:
  /// **'Portfolio Overview'**
  String get portfolioOverview;

  /// No description provided for @totalSavings.
  ///
  /// In en, this message translates to:
  /// **'Total Savings'**
  String get totalSavings;

  /// No description provided for @activeAccounts.
  ///
  /// In en, this message translates to:
  /// **'active accounts'**
  String get activeAccounts;

  /// No description provided for @loanPortfolio.
  ///
  /// In en, this message translates to:
  /// **'Loan Portfolio'**
  String get loanPortfolio;

  /// No description provided for @outstandingPortfolio.
  ///
  /// In en, this message translates to:
  /// **'Outstanding portfolio'**
  String get outstandingPortfolio;

  /// No description provided for @members2.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get members2;

  /// No description provided for @assignedMembers.
  ///
  /// In en, this message translates to:
  /// **'Assigned Members'**
  String get assignedMembers;

  /// No description provided for @overdueLoans.
  ///
  /// In en, this message translates to:
  /// **'Overdue Loans'**
  String get overdueLoans;

  /// No description provided for @actionRequired.
  ///
  /// In en, this message translates to:
  /// **'Action Required'**
  String get actionRequired;

  /// No description provided for @allLoansRegular.
  ///
  /// In en, this message translates to:
  /// **'All loans regular'**
  String get allLoansRegular;

  /// No description provided for @quickNavigation.
  ///
  /// In en, this message translates to:
  /// **'Quick Navigation'**
  String get quickNavigation;

  /// No description provided for @memberDirectory.
  ///
  /// In en, this message translates to:
  /// **'Member Directory'**
  String get memberDirectory;

  /// No description provided for @searchMembersDetails.
  ///
  /// In en, this message translates to:
  /// **'Search members & details'**
  String get searchMembersDetails;

  /// No description provided for @viewAllSavingsAccounts.
  ///
  /// In en, this message translates to:
  /// **'View all savings accounts'**
  String get viewAllSavingsAccounts;

  /// No description provided for @repaymentInstallmentDetails.
  ///
  /// In en, this message translates to:
  /// **'Repayment & installment details'**
  String get repaymentInstallmentDetails;

  /// No description provided for @collectionHistoryReceipts.
  ///
  /// In en, this message translates to:
  /// **'Collection History & Receipts'**
  String get collectionHistoryReceipts;

  /// No description provided for @viewLogsMoneyReceipts.
  ///
  /// In en, this message translates to:
  /// **'View logs & money receipts'**
  String get viewLogsMoneyReceipts;

  /// No description provided for @todaySTotalCollection.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Total Collection'**
  String get todaySTotalCollection;

  /// No description provided for @valueOfTarget.
  ///
  /// In en, this message translates to:
  /// **'{value}% of Target'**
  String valueOfTarget(Object value);

  /// No description provided for @cashInHand.
  ///
  /// In en, this message translates to:
  /// **'Cash in Hand'**
  String get cashInHand;

  /// No description provided for @expectedToday.
  ///
  /// In en, this message translates to:
  /// **'Expected Today'**
  String get expectedToday;

  /// No description provided for @loanAccounts.
  ///
  /// In en, this message translates to:
  /// **'Loan Accounts'**
  String get loanAccounts;

  /// No description provided for @daily2.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get daily2;

  /// No description provided for @weekly2.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get weekly2;

  /// No description provided for @monthly2.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get monthly2;

  /// No description provided for @searchByLoanNoMemberName.
  ///
  /// In en, this message translates to:
  /// **'Search by A/C no, member name or phone...'**
  String get searchByLoanNoMemberName;

  /// No description provided for @allLoans.
  ///
  /// In en, this message translates to:
  /// **'All Loans'**
  String get allLoans;

  /// No description provided for @active.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get active;

  /// No description provided for @closedSettled.
  ///
  /// In en, this message translates to:
  /// **'Closed / Settled'**
  String get closedSettled;

  /// No description provided for @applyLoan2.
  ///
  /// In en, this message translates to:
  /// **'Apply Loan'**
  String get applyLoan2;

  /// No description provided for @loadingLoanDetails.
  ///
  /// In en, this message translates to:
  /// **'Loading loan details...'**
  String get loadingLoanDetails;

  /// No description provided for @noLoansMatchingSearch.
  ///
  /// In en, this message translates to:
  /// **'No loans matching \"{search}\"'**
  String noLoansMatchingSearch(Object search);

  /// No description provided for @noLoanRecordsFound.
  ///
  /// In en, this message translates to:
  /// **'No loan records found'**
  String get noLoanRecordsFound;

  /// No description provided for @generalLoan.
  ///
  /// In en, this message translates to:
  /// **'General Loan'**
  String get generalLoan;

  /// No description provided for @installment2.
  ///
  /// In en, this message translates to:
  /// **'Installment'**
  String get installment2;

  /// No description provided for @outstandingBalance.
  ///
  /// In en, this message translates to:
  /// **'Outstanding Balance'**
  String get outstandingBalance;

  /// No description provided for @lastPayment.
  ///
  /// In en, this message translates to:
  /// **'Last Payment:'**
  String get lastPayment;

  /// No description provided for @noPaymentYet.
  ///
  /// In en, this message translates to:
  /// **'No payment yet'**
  String get noPaymentYet;

  /// No description provided for @searchByNameMemberNoOr.
  ///
  /// In en, this message translates to:
  /// **'Search by name, A/C no or phone...'**
  String get searchByNameMemberNoOr;

  /// No description provided for @allMembers.
  ///
  /// In en, this message translates to:
  /// **'All Members'**
  String get allMembers;

  /// No description provided for @active2.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get active2;

  /// No description provided for @inactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get inactive;

  /// No description provided for @loadingMemberList.
  ///
  /// In en, this message translates to:
  /// **'Loading member list...'**
  String get loadingMemberList;

  /// No description provided for @noMembersFound.
  ///
  /// In en, this message translates to:
  /// **'No members found'**
  String get noMembersFound;

  /// No description provided for @noMembersMatchYourSearchCriteria.
  ///
  /// In en, this message translates to:
  /// **'No members match your search criteria'**
  String get noMembersMatchYourSearchCriteria;

  /// No description provided for @newMember2.
  ///
  /// In en, this message translates to:
  /// **'New Member'**
  String get newMember2;

  /// No description provided for @unknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get unknown;

  /// No description provided for @selectMemberPhoto.
  ///
  /// In en, this message translates to:
  /// **'Select Member Photo'**
  String get selectMemberPhoto;

  /// No description provided for @takePhotoWithCamera.
  ///
  /// In en, this message translates to:
  /// **'Take Photo with Camera'**
  String get takePhotoWithCamera;

  /// No description provided for @chooseFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from Gallery'**
  String get chooseFromGallery;

  /// No description provided for @removePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove Photo'**
  String get removePhoto;

  /// No description provided for @pleaseFillAllRequiredFieldsCorrectly.
  ///
  /// In en, this message translates to:
  /// **'Please fill all required fields correctly'**
  String get pleaseFillAllRequiredFieldsCorrectly;

  /// No description provided for @pleaseSelectAnAreaSamity.
  ///
  /// In en, this message translates to:
  /// **'Please select an area/samity'**
  String get pleaseSelectAnAreaSamity;

  /// No description provided for @memberMembernameMembernoRegisteredSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Member {memberName} registered successfully!{memberNo}'**
  String memberMembernameMembernoRegisteredSuccessfully(
    Object memberName,
    Object memberNo,
  );

  /// No description provided for @failedToRegisterMemberErrmsg.
  ///
  /// In en, this message translates to:
  /// **'Failed to register member:\n{errMsg}'**
  String failedToRegisterMemberErrmsg(Object errMsg);

  /// No description provided for @registerNewMember.
  ///
  /// In en, this message translates to:
  /// **'Register New Member'**
  String get registerNewMember;

  /// No description provided for @completeRegistration.
  ///
  /// In en, this message translates to:
  /// **'Complete Registration'**
  String get completeRegistration;

  /// No description provided for @memberPhotoOptional.
  ///
  /// In en, this message translates to:
  /// **'Member Photo (Optional)'**
  String get memberPhotoOptional;

  /// No description provided for @takeAPhotoWithCameraOr.
  ///
  /// In en, this message translates to:
  /// **'Take a photo with camera or choose from gallery'**
  String get takeAPhotoWithCameraOr;

  /// No description provided for @changePhoto.
  ///
  /// In en, this message translates to:
  /// **'Change Photo ›'**
  String get changePhoto;

  /// No description provided for @addPhoto.
  ///
  /// In en, this message translates to:
  /// **'+ Add Photo ›'**
  String get addPhoto;

  /// No description provided for @basicInformation.
  ///
  /// In en, this message translates to:
  /// **'Basic Information *'**
  String get basicInformation;

  /// No description provided for @fullNameEnglish.
  ///
  /// In en, this message translates to:
  /// **'Full Name (English) *'**
  String get fullNameEnglish;

  /// No description provided for @eGRashedaBegum.
  ///
  /// In en, this message translates to:
  /// **'e.g. Rasheda Begum'**
  String get eGRashedaBegum;

  /// No description provided for @nameIsRequired.
  ///
  /// In en, this message translates to:
  /// **'Name is required'**
  String get nameIsRequired;

  /// No description provided for @nameInBengali.
  ///
  /// In en, this message translates to:
  /// **'Name (in Bengali)'**
  String get nameInBengali;

  /// No description provided for @mobileNumber.
  ///
  /// In en, this message translates to:
  /// **'Mobile Number'**
  String get mobileNumber;

  /// No description provided for @nidSmartCard.
  ///
  /// In en, this message translates to:
  /// **'NID / Smart Card'**
  String get nidSmartCard;

  /// No description provided for @gender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get gender;

  /// No description provided for @female.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get female;

  /// No description provided for @male.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get male;

  /// No description provided for @other.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get other;

  /// No description provided for @membershipDate.
  ///
  /// In en, this message translates to:
  /// **'Membership Date *'**
  String get membershipDate;

  /// No description provided for @dateOfBirth.
  ///
  /// In en, this message translates to:
  /// **'Date of Birth'**
  String get dateOfBirth;

  /// No description provided for @select.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get select;

  /// No description provided for @familyOccupation.
  ///
  /// In en, this message translates to:
  /// **'Family & Occupation'**
  String get familyOccupation;

  /// No description provided for @fatherHusbandName.
  ///
  /// In en, this message translates to:
  /// **'Father / Husband Name'**
  String get fatherHusbandName;

  /// No description provided for @enterName.
  ///
  /// In en, this message translates to:
  /// **'Enter name'**
  String get enterName;

  /// No description provided for @motherName.
  ///
  /// In en, this message translates to:
  /// **'Mother Name'**
  String get motherName;

  /// No description provided for @enterMotherName.
  ///
  /// In en, this message translates to:
  /// **'Enter mother name'**
  String get enterMotherName;

  /// No description provided for @occupation.
  ///
  /// In en, this message translates to:
  /// **'Occupation'**
  String get occupation;

  /// No description provided for @eGSmallBusinessTailorHomemaker.
  ///
  /// In en, this message translates to:
  /// **'e.g. Small Business, Tailor, Homemaker'**
  String get eGSmallBusinessTailorHomemaker;

  /// No description provided for @areaAddress.
  ///
  /// In en, this message translates to:
  /// **'Area & Address *'**
  String get areaAddress;

  /// No description provided for @failedToLoadAreas.
  ///
  /// In en, this message translates to:
  /// **'Failed to load areas'**
  String get failedToLoadAreas;

  /// No description provided for @areaSamity.
  ///
  /// In en, this message translates to:
  /// **'Area / Samity *'**
  String get areaSamity;

  /// No description provided for @selectArea.
  ///
  /// In en, this message translates to:
  /// **'Select area'**
  String get selectArea;

  /// No description provided for @areaIsRequired.
  ///
  /// In en, this message translates to:
  /// **'Area is required'**
  String get areaIsRequired;

  /// No description provided for @addressResidence.
  ///
  /// In en, this message translates to:
  /// **'Address / Residence'**
  String get addressResidence;

  /// No description provided for @villageRoadThanaDistrict.
  ///
  /// In en, this message translates to:
  /// **'Village, Road, Thana, District...'**
  String get villageRoadThanaDistrict;

  /// No description provided for @nomineeDetailsOptional.
  ///
  /// In en, this message translates to:
  /// **'Nominee Details (Optional)'**
  String get nomineeDetailsOptional;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'+ Add'**
  String get add;

  /// No description provided for @noNomineesAddedYetTapAdd.
  ///
  /// In en, this message translates to:
  /// **'No nominees added yet. Tap \"+ Add\" above to add one.'**
  String get noNomineesAddedYetTapAdd;

  /// No description provided for @nominee.
  ///
  /// In en, this message translates to:
  /// **'Nominee'**
  String get nominee;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @nomineeName.
  ///
  /// In en, this message translates to:
  /// **'Nominee Name *'**
  String get nomineeName;

  /// No description provided for @relationship.
  ///
  /// In en, this message translates to:
  /// **'Relationship'**
  String get relationship;

  /// No description provided for @eGSpouseSon.
  ///
  /// In en, this message translates to:
  /// **'e.g. Spouse, Son'**
  String get eGSpouseSon;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share (%)'**
  String get share;

  /// No description provided for @mobile.
  ///
  /// In en, this message translates to:
  /// **'Mobile'**
  String get mobile;

  /// No description provided for @nid.
  ///
  /// In en, this message translates to:
  /// **'NID'**
  String get nid;

  /// No description provided for @remarksNotesOptional.
  ///
  /// In en, this message translates to:
  /// **'Remarks & Notes (Optional)'**
  String get remarksNotesOptional;

  /// No description provided for @additionalNotes.
  ///
  /// In en, this message translates to:
  /// **'Additional Notes'**
  String get additionalNotes;

  /// No description provided for @enterAnyNotes.
  ///
  /// In en, this message translates to:
  /// **'Enter any notes...'**
  String get enterAnyNotes;

  /// No description provided for @takeWithCamera.
  ///
  /// In en, this message translates to:
  /// **'Take with Camera'**
  String get takeWithCamera;

  /// No description provided for @pleaseFillAllRequiredFields.
  ///
  /// In en, this message translates to:
  /// **'Please fill all required fields'**
  String get pleaseFillAllRequiredFields;

  /// No description provided for @pleaseSelectAnArea.
  ///
  /// In en, this message translates to:
  /// **'Please select an area'**
  String get pleaseSelectAnArea;

  /// No description provided for @pleaseSelectASavingsProgram.
  ///
  /// In en, this message translates to:
  /// **'Please select a savings program'**
  String get pleaseSelectASavingsProgram;

  /// No description provided for @pleaseSelectALoanProduct.
  ///
  /// In en, this message translates to:
  /// **'Please select a loan product'**
  String get pleaseSelectALoanProduct;

  /// No description provided for @pleaseEnterAValidLoanAmount.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid loan amount'**
  String get pleaseEnterAValidLoanAmount;

  /// No description provided for @pleaseEnterValidLoanTerm.
  ///
  /// In en, this message translates to:
  /// **'Please enter valid loan term'**
  String get pleaseEnterValidLoanTerm;

  /// No description provided for @onboardingFailed.
  ///
  /// In en, this message translates to:
  /// **'Onboarding failed'**
  String get onboardingFailed;

  /// No description provided for @onboardingSuccessful.
  ///
  /// In en, this message translates to:
  /// **'Onboarding Successful!'**
  String get onboardingSuccessful;

  /// No description provided for @memberAndAccountsHaveBeenSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Member and accounts have been successfully registered.'**
  String get memberAndAccountsHaveBeenSuccessfully;

  /// No description provided for @memberName.
  ///
  /// In en, this message translates to:
  /// **'Member Name'**
  String get memberName;

  /// No description provided for @memberNo.
  ///
  /// In en, this message translates to:
  /// **'Account No'**
  String get memberNo;

  /// No description provided for @savingsACNo.
  ///
  /// In en, this message translates to:
  /// **'Savings A/C No'**
  String get savingsACNo;

  /// No description provided for @loanACNo.
  ///
  /// In en, this message translates to:
  /// **'Loan A/C No'**
  String get loanACNo;

  /// No description provided for @disbursedLoan.
  ///
  /// In en, this message translates to:
  /// **'Disbursed Loan'**
  String get disbursedLoan;

  /// No description provided for @newOnboard.
  ///
  /// In en, this message translates to:
  /// **'New Onboard'**
  String get newOnboard;

  /// No description provided for @viewMember.
  ///
  /// In en, this message translates to:
  /// **'View Member'**
  String get viewMember;

  /// No description provided for @allInOneRegistration.
  ///
  /// In en, this message translates to:
  /// **'All-in-One Registration'**
  String get allInOneRegistration;

  /// No description provided for @resetForm.
  ///
  /// In en, this message translates to:
  /// **'Reset Form'**
  String get resetForm;

  /// No description provided for @memberInformation.
  ///
  /// In en, this message translates to:
  /// **'Member Information'**
  String get memberInformation;

  /// No description provided for @addPhotoOptional.
  ///
  /// In en, this message translates to:
  /// **'Add Photo (Optional)'**
  String get addPhotoOptional;

  /// No description provided for @membershipDate2.
  ///
  /// In en, this message translates to:
  /// **'Membership Date *'**
  String get membershipDate2;

  /// No description provided for @eGJohnDoe.
  ///
  /// In en, this message translates to:
  /// **'e.g. John Doe'**
  String get eGJohnDoe;

  /// No description provided for @nameIsRequired2.
  ///
  /// In en, this message translates to:
  /// **'Name is required'**
  String get nameIsRequired2;

  /// No description provided for @nameInBangla.
  ///
  /// In en, this message translates to:
  /// **'Name in Bangla'**
  String get nameInBangla;

  /// No description provided for @fatherHusband.
  ///
  /// In en, this message translates to:
  /// **'Father / Husband'**
  String get fatherHusband;

  /// No description provided for @fatherHusband2.
  ///
  /// In en, this message translates to:
  /// **'Father/Husband'**
  String get fatherHusband2;

  /// No description provided for @mother.
  ///
  /// In en, this message translates to:
  /// **'Mother'**
  String get mother;

  /// No description provided for @selectDob.
  ///
  /// In en, this message translates to:
  /// **'Select DOB'**
  String get selectDob;

  /// No description provided for @nidNumber.
  ///
  /// In en, this message translates to:
  /// **'NID Number'**
  String get nidNumber;

  /// No description provided for @nationalId.
  ///
  /// In en, this message translates to:
  /// **'National ID'**
  String get nationalId;

  /// No description provided for @eGBusinessTeacher.
  ///
  /// In en, this message translates to:
  /// **'e.g. Business, Teacher'**
  String get eGBusinessTeacher;

  /// No description provided for @selectArea2.
  ///
  /// In en, this message translates to:
  /// **'Select Area'**
  String get selectArea2;

  /// No description provided for @failedToLoadAreas2.
  ///
  /// In en, this message translates to:
  /// **'Failed to load areas'**
  String get failedToLoadAreas2;

  /// No description provided for @address.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get address;

  /// No description provided for @villageUnionPostDistrict.
  ///
  /// In en, this message translates to:
  /// **'Village, Union, Post, District'**
  String get villageUnionPostDistrict;

  /// No description provided for @status2.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get status2;

  /// No description provided for @active3.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get active3;

  /// No description provided for @inactive2.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get inactive2;

  /// No description provided for @suspended.
  ///
  /// In en, this message translates to:
  /// **'Suspended'**
  String get suspended;

  /// No description provided for @closed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get closed;

  /// No description provided for @notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notes;

  /// No description provided for @optionalNotes.
  ///
  /// In en, this message translates to:
  /// **'Optional notes'**
  String get optionalNotes;

  /// No description provided for @nomineesInformation.
  ///
  /// In en, this message translates to:
  /// **'Nominees Information'**
  String get nomineesInformation;

  /// No description provided for @addNominee.
  ///
  /// In en, this message translates to:
  /// **'Add Nominee'**
  String get addNominee;

  /// No description provided for @noNomineesAddedYet.
  ///
  /// In en, this message translates to:
  /// **'No nominees added yet'**
  String get noNomineesAddedYet;

  /// No description provided for @nomineeName2.
  ///
  /// In en, this message translates to:
  /// **'Nominee Name'**
  String get nomineeName2;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullName;

  /// No description provided for @relation.
  ///
  /// In en, this message translates to:
  /// **'Relation'**
  String get relation;

  /// No description provided for @relation2.
  ///
  /// In en, this message translates to:
  /// **'Relation'**
  String get relation2;

  /// No description provided for @savingsAccountOpening.
  ///
  /// In en, this message translates to:
  /// **'Savings Account Opening'**
  String get savingsAccountOpening;

  /// No description provided for @savingsProgram.
  ///
  /// In en, this message translates to:
  /// **'Savings Program *'**
  String get savingsProgram;

  /// No description provided for @selectSavingsProgram.
  ///
  /// In en, this message translates to:
  /// **'Select Savings Program'**
  String get selectSavingsProgram;

  /// No description provided for @programIsRequired.
  ///
  /// In en, this message translates to:
  /// **'Program is required'**
  String get programIsRequired;

  /// No description provided for @failedToLoadPrograms.
  ///
  /// In en, this message translates to:
  /// **'Failed to load programs'**
  String get failedToLoadPrograms;

  /// No description provided for @openingDate.
  ///
  /// In en, this message translates to:
  /// **'Opening Date *'**
  String get openingDate;

  /// No description provided for @loanAccountOptional.
  ///
  /// In en, this message translates to:
  /// **'Loan Account (Optional)'**
  String get loanAccountOptional;

  /// No description provided for @alsoCreateALoanAccountFor.
  ///
  /// In en, this message translates to:
  /// **'Also create a loan account for this member'**
  String get alsoCreateALoanAccountFor;

  /// No description provided for @loanProduct.
  ///
  /// In en, this message translates to:
  /// **'Loan Product *'**
  String get loanProduct;

  /// No description provided for @selectLoanProduct.
  ///
  /// In en, this message translates to:
  /// **'Select Loan Product'**
  String get selectLoanProduct;

  /// No description provided for @productIsRequired.
  ///
  /// In en, this message translates to:
  /// **'Product is required'**
  String get productIsRequired;

  /// No description provided for @failedToLoadProducts.
  ///
  /// In en, this message translates to:
  /// **'Failed to load products'**
  String get failedToLoadProducts;

  /// No description provided for @percentage.
  ///
  /// In en, this message translates to:
  /// **'Percentage (%)'**
  String get percentage;

  /// No description provided for @interestRate.
  ///
  /// In en, this message translates to:
  /// **'Interest Rate (%) *'**
  String get interestRate;

  /// No description provided for @termCount.
  ///
  /// In en, this message translates to:
  /// **'Term (Count) *'**
  String get termCount;

  /// No description provided for @eG12.
  ///
  /// In en, this message translates to:
  /// **'e.g. 12'**
  String get eG12;

  /// No description provided for @principal.
  ///
  /// In en, this message translates to:
  /// **'Principal'**
  String get principal;

  /// No description provided for @interest.
  ///
  /// In en, this message translates to:
  /// **'Interest'**
  String get interest;

  /// No description provided for @totalPayable.
  ///
  /// In en, this message translates to:
  /// **'Total Payable'**
  String get totalPayable;

  /// No description provided for @installment3.
  ///
  /// In en, this message translates to:
  /// **'Installment'**
  String get installment3;

  /// No description provided for @applicationDate.
  ///
  /// In en, this message translates to:
  /// **'Application Date'**
  String get applicationDate;

  /// No description provided for @disbursement.
  ///
  /// In en, this message translates to:
  /// **'Disbursement *'**
  String get disbursement;

  /// No description provided for @firstDueDate.
  ///
  /// In en, this message translates to:
  /// **'First Due Date *'**
  String get firstDueDate;

  /// No description provided for @paymentMethod.
  ///
  /// In en, this message translates to:
  /// **'Payment Method *'**
  String get paymentMethod;

  /// No description provided for @loanPurposeBusiness.
  ///
  /// In en, this message translates to:
  /// **'Loan Purpose / Business'**
  String get loanPurposeBusiness;

  /// No description provided for @eGGroceryStoreExpansion.
  ///
  /// In en, this message translates to:
  /// **'e.g. Grocery store expansion'**
  String get eGGroceryStoreExpansion;

  /// No description provided for @guarantorsInformation.
  ///
  /// In en, this message translates to:
  /// **'Guarantors Information'**
  String get guarantorsInformation;

  /// No description provided for @addGuarantor.
  ///
  /// In en, this message translates to:
  /// **'Add Guarantor'**
  String get addGuarantor;

  /// No description provided for @guarantor.
  ///
  /// In en, this message translates to:
  /// **'Guarantor'**
  String get guarantor;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @guarantorName.
  ///
  /// In en, this message translates to:
  /// **'Guarantor name'**
  String get guarantorName;

  /// No description provided for @pleaseSelectAMember.
  ///
  /// In en, this message translates to:
  /// **'Please select a member'**
  String get pleaseSelectAMember;

  /// No description provided for @pleaseSelectASavingsProgram2.
  ///
  /// In en, this message translates to:
  /// **'Please select a savings program'**
  String get pleaseSelectASavingsProgram2;

  /// No description provided for @savingsAccountAccountnoOpenedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Savings account {accountNo} opened successfully!'**
  String savingsAccountAccountnoOpenedSuccessfully(Object accountNo);

  /// No description provided for @failedToOpenSavingsAccountErrmsg.
  ///
  /// In en, this message translates to:
  /// **'Failed to open savings account:\n{errMsg}'**
  String failedToOpenSavingsAccountErrmsg(Object errMsg);

  /// No description provided for @openSavingsAccount2.
  ///
  /// In en, this message translates to:
  /// **'Open Savings Account'**
  String get openSavingsAccount2;

  /// No description provided for @activateSavingsAccount.
  ///
  /// In en, this message translates to:
  /// **'Activate Savings Account'**
  String get activateSavingsAccount;

  /// No description provided for @selectMember.
  ///
  /// In en, this message translates to:
  /// **'Select Member *'**
  String get selectMember;

  /// No description provided for @change.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get change;

  /// No description provided for @no.
  ///
  /// In en, this message translates to:
  /// **'No:'**
  String get no;

  /// No description provided for @searchByNamePhoneOrMember.
  ///
  /// In en, this message translates to:
  /// **'Search by name, phone or A/C no...'**
  String get searchByNamePhoneOrMember;

  /// No description provided for @savingsSchemeProgram.
  ///
  /// In en, this message translates to:
  /// **'Savings Scheme / Program *'**
  String get savingsSchemeProgram;

  /// No description provided for @failedToLoadProgramsE.
  ///
  /// In en, this message translates to:
  /// **'Failed to load programs: {e}'**
  String failedToLoadProgramsE(Object e);

  /// No description provided for @noActiveSavingsProgramsFound.
  ///
  /// In en, this message translates to:
  /// **'No active savings programs found'**
  String get noActiveSavingsProgramsFound;

  /// No description provided for @selectSavingsProgram2.
  ///
  /// In en, this message translates to:
  /// **'Select Savings Program *'**
  String get selectSavingsProgram2;

  /// No description provided for @programIsRequired2.
  ///
  /// In en, this message translates to:
  /// **'Program is required'**
  String get programIsRequired2;

  /// No description provided for @frequency.
  ///
  /// In en, this message translates to:
  /// **'Frequency'**
  String get frequency;

  /// No description provided for @expectedDeposit.
  ///
  /// In en, this message translates to:
  /// **'Expected Deposit'**
  String get expectedDeposit;

  /// No description provided for @minDeposit.
  ///
  /// In en, this message translates to:
  /// **'Min Deposit'**
  String get minDeposit;

  /// No description provided for @accountDetailsInitialDeposit.
  ///
  /// In en, this message translates to:
  /// **'Account Details & Initial Deposit'**
  String get accountDetailsInitialDeposit;

  /// No description provided for @openingBalanceInitialDepositCash.
  ///
  /// In en, this message translates to:
  /// **'Opening Balance / Initial Deposit (Cash)'**
  String get openingBalanceInitialDepositCash;

  /// No description provided for @enterValidAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter valid amount'**
  String get enterValidAmount;

  /// No description provided for @expectedDeposit2.
  ///
  /// In en, this message translates to:
  /// **'Expected Deposit'**
  String get expectedDeposit2;

  /// No description provided for @minDepositLimit.
  ///
  /// In en, this message translates to:
  /// **'Min Deposit Limit'**
  String get minDepositLimit;

  /// No description provided for @remarksNotesOptional2.
  ///
  /// In en, this message translates to:
  /// **'Remarks & Notes (Optional)'**
  String get remarksNotesOptional2;

  /// No description provided for @additionalDetails.
  ///
  /// In en, this message translates to:
  /// **'Additional details'**
  String get additionalDetails;

  /// No description provided for @enterAnyNotes2.
  ///
  /// In en, this message translates to:
  /// **'Enter any notes...'**
  String get enterAnyNotes2;

  /// No description provided for @daily3.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get daily3;

  /// No description provided for @weekly3.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get weekly3;

  /// No description provided for @monthly3.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get monthly3;

  /// No description provided for @searchByAccountMemberNameOr.
  ///
  /// In en, this message translates to:
  /// **'Search by account, member name or phone...'**
  String get searchByAccountMemberNameOr;

  /// No description provided for @allAccounts.
  ///
  /// In en, this message translates to:
  /// **'All Accounts'**
  String get allAccounts;

  /// No description provided for @inactiveClosed.
  ///
  /// In en, this message translates to:
  /// **'Inactive / Closed'**
  String get inactiveClosed;

  /// No description provided for @openSavings2.
  ///
  /// In en, this message translates to:
  /// **'Open Savings'**
  String get openSavings2;

  /// No description provided for @loadingSavingsAccounts.
  ///
  /// In en, this message translates to:
  /// **'Loading savings accounts...'**
  String get loadingSavingsAccounts;

  /// No description provided for @failedToLoadAccountsE.
  ///
  /// In en, this message translates to:
  /// **'Failed to load accounts: {e}'**
  String failedToLoadAccountsE(Object e);

  /// No description provided for @noAccountsMatchingSearch.
  ///
  /// In en, this message translates to:
  /// **'No accounts matching \"{search}\"'**
  String noAccountsMatchingSearch(Object search);

  /// No description provided for @noSavingsAccountsFound.
  ///
  /// In en, this message translates to:
  /// **'No savings accounts found'**
  String get noSavingsAccountsFound;

  /// No description provided for @savingsScheme.
  ///
  /// In en, this message translates to:
  /// **'Savings Scheme'**
  String get savingsScheme;

  /// No description provided for @currentBalance.
  ///
  /// In en, this message translates to:
  /// **'Current Balance'**
  String get currentBalance;

  /// No description provided for @cashSettlementClosing.
  ///
  /// In en, this message translates to:
  /// **'Cash Settlement & Closing'**
  String get cashSettlementClosing;

  /// No description provided for @loadingSettlements.
  ///
  /// In en, this message translates to:
  /// **'Loading settlements...'**
  String get loadingSettlements;

  /// No description provided for @failedToLoadSettlementsE.
  ///
  /// In en, this message translates to:
  /// **'Failed to load settlements: {e}'**
  String failedToLoadSettlementsE(Object e);

  /// No description provided for @noCashSettlementsFoundForThis.
  ///
  /// In en, this message translates to:
  /// **'No cash settlements found for this filter.'**
  String get noCashSettlementsFoundForThis;

  /// No description provided for @newSettlement.
  ///
  /// In en, this message translates to:
  /// **'New Settlement'**
  String get newSettlement;

  /// No description provided for @pending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get pending;

  /// No description provided for @receivedClosed.
  ///
  /// In en, this message translates to:
  /// **'Received & Closed'**
  String get receivedClosed;

  /// No description provided for @totalCollection2.
  ///
  /// In en, this message translates to:
  /// **'Total Collection'**
  String get totalCollection2;

  /// No description provided for @submitted.
  ///
  /// In en, this message translates to:
  /// **'Submitted'**
  String get submitted;

  /// No description provided for @remaining.
  ///
  /// In en, this message translates to:
  /// **'Remaining'**
  String get remaining;

  /// No description provided for @awaitingVerification.
  ///
  /// In en, this message translates to:
  /// **'Awaiting verification'**
  String get awaitingVerification;

  /// No description provided for @loanInstallments.
  ///
  /// In en, this message translates to:
  /// **'Loan Installments'**
  String get loanInstallments;

  /// No description provided for @otherCollection.
  ///
  /// In en, this message translates to:
  /// **'Other Collection'**
  String get otherCollection;

  /// No description provided for @cashSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Cash Submitted'**
  String get cashSubmitted;

  /// No description provided for @remainingVariance.
  ///
  /// In en, this message translates to:
  /// **'Remaining Variance'**
  String get remainingVariance;

  /// No description provided for @notes2.
  ///
  /// In en, this message translates to:
  /// **'Notes:'**
  String get notes2;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @cashSubmittedMustBeGreaterThan.
  ///
  /// In en, this message translates to:
  /// **'Cash submitted must be greater than 0'**
  String get cashSubmittedMustBeGreaterThan;

  /// No description provided for @settlementStlnoSubmittedSuccessfullyToBranch.
  ///
  /// In en, this message translates to:
  /// **'Settlement {stlNo} submitted successfully to branch vault!'**
  String settlementStlnoSubmittedSuccessfullyToBranch(Object stlNo);

  /// No description provided for @failedToSubmitSettlementE.
  ///
  /// In en, this message translates to:
  /// **'Failed to submit settlement: {e}'**
  String failedToSubmitSettlementE(Object e);

  /// No description provided for @depositCollectedCashToBranchCashier.
  ///
  /// In en, this message translates to:
  /// **'Deposit collected cash to branch cashier / vault and close daily accounts.'**
  String get depositCollectedCashToBranchCashier;

  /// No description provided for @settlementDate.
  ///
  /// In en, this message translates to:
  /// **'Settlement Date'**
  String get settlementDate;

  /// No description provided for @changeDate.
  ///
  /// In en, this message translates to:
  /// **'Change Date'**
  String get changeDate;

  /// No description provided for @totalCollectionsAutoCalculated.
  ///
  /// In en, this message translates to:
  /// **'Total Collections (Auto Calculated)'**
  String get totalCollectionsAutoCalculated;

  /// No description provided for @recalculate.
  ///
  /// In en, this message translates to:
  /// **'Recalculate'**
  String get recalculate;

  /// No description provided for @savings3.
  ///
  /// In en, this message translates to:
  /// **'Savings'**
  String get savings3;

  /// No description provided for @loanInstallments2.
  ///
  /// In en, this message translates to:
  /// **'Loan Installments'**
  String get loanInstallments2;

  /// No description provided for @cashSubmittedToVault.
  ///
  /// In en, this message translates to:
  /// **'Cash Submitted to Vault *'**
  String get cashSubmittedToVault;

  /// No description provided for @exactAmount.
  ///
  /// In en, this message translates to:
  /// **'Exact Amount'**
  String get exactAmount;

  /// No description provided for @pleaseEnterAmount.
  ///
  /// In en, this message translates to:
  /// **'Please enter amount'**
  String get pleaseEnterAmount;

  /// No description provided for @enterAValidAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid amount'**
  String get enterAValidAmount;

  /// No description provided for @balancedExactMatch.
  ///
  /// In en, this message translates to:
  /// **'Balanced (Exact Match)'**
  String get balancedExactMatch;

  /// No description provided for @submittedCashMatchesCollectionAmountPerfectly.
  ///
  /// In en, this message translates to:
  /// **'Submitted cash matches collection amount perfectly.'**
  String get submittedCashMatchesCollectionAmountPerfectly;

  /// No description provided for @remainingCashValue.
  ///
  /// In en, this message translates to:
  /// **'Remaining Cash: {value}'**
  String remainingCashValue(Object value);

  /// No description provided for @thisBalanceWillRemainInYour.
  ///
  /// In en, this message translates to:
  /// **'This balance will remain in your personal custody.'**
  String get thisBalanceWillRemainInYour;

  /// No description provided for @surplusCashValue.
  ///
  /// In en, this message translates to:
  /// **'Surplus Cash: {value}'**
  String surplusCashValue(Object value);

  /// No description provided for @submittingMoreCashThanCollectionsRecorded.
  ///
  /// In en, this message translates to:
  /// **'Submitting more cash than collections recorded.'**
  String get submittingMoreCashThanCollectionsRecorded;

  /// No description provided for @notesOptional.
  ///
  /// In en, this message translates to:
  /// **'Notes (Optional)'**
  String get notesOptional;

  /// No description provided for @eGHandedOverCenterCollection.
  ///
  /// In en, this message translates to:
  /// **'e.g., Handed over center collection'**
  String get eGHandedOverCenterCollection;

  /// No description provided for @submitSettlementToVault.
  ///
  /// In en, this message translates to:
  /// **'Submit Settlement to Vault'**
  String get submitSettlementToVault;

  /// No description provided for @anUnexpectedErrorOccurred.
  ///
  /// In en, this message translates to:
  /// **'An unexpected error occurred.'**
  String get anUnexpectedErrorOccurred;

  /// No description provided for @noInternetConnectionPleaseCheckYour.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Please check your network connection.'**
  String get noInternetConnectionPleaseCheckYour;

  /// No description provided for @cannotConnectToServerPleaseCheck.
  ///
  /// In en, this message translates to:
  /// **'Cannot connect to server. Please check your internet connection.'**
  String get cannotConnectToServerPleaseCheck;

  /// No description provided for @connectionTimedOutPleaseTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Connection timed out. Please try again later.'**
  String get connectionTimedOutPleaseTryAgain;

  /// No description provided for @sessionExpiredPleaseLogInAgain.
  ///
  /// In en, this message translates to:
  /// **'Session expired. Please log in again.'**
  String get sessionExpiredPleaseLogInAgain;

  /// No description provided for @youDoNotHavePermissionFor.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission for this action.'**
  String get youDoNotHavePermissionFor;

  /// No description provided for @requestedResourceWasNotFound.
  ///
  /// In en, this message translates to:
  /// **'Requested resource was not found.'**
  String get requestedResourceWasNotFound;

  /// No description provided for @serverErrorOccurredPleaseTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Server error occurred. Please try again later.'**
  String get serverErrorOccurredPleaseTryAgain;

  /// No description provided for @anErrorOccurredPleaseTryAgain.
  ///
  /// In en, this message translates to:
  /// **'An error occurred. Please try again.'**
  String get anErrorOccurredPleaseTryAgain;

  /// No description provided for @connectionTimedOutPleaseTryAgain2.
  ///
  /// In en, this message translates to:
  /// **'Connection timed out. Please try again.'**
  String get connectionTimedOutPleaseTryAgain2;

  /// No description provided for @noInternetConnectionOrServerUnreachable.
  ///
  /// In en, this message translates to:
  /// **'No internet connection or server unreachable. Please check your network.'**
  String get noInternetConnectionOrServerUnreachable;

  /// No description provided for @yourSessionHasExpiredPleaseLog.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Please log in again.'**
  String get yourSessionHasExpiredPleaseLog;

  /// No description provided for @youDoNotHavePermissionTo.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to perform this action.'**
  String get youDoNotHavePermissionTo;

  /// No description provided for @requestedDataWasNotFoundOn.
  ///
  /// In en, this message translates to:
  /// **'Requested data was not found on the server.'**
  String get requestedDataWasNotFoundOn;

  /// No description provided for @invalidDataSubmittedPleaseCheckThe.
  ///
  /// In en, this message translates to:
  /// **'Invalid data submitted. Please check the inputs.'**
  String get invalidDataSubmittedPleaseCheckThe;

  /// No description provided for @serverEncounteredAnErrorStatuscodePlease.
  ///
  /// In en, this message translates to:
  /// **'Server encountered an error ({statusCode}). Please try again later.'**
  String serverEncounteredAnErrorStatuscodePlease(Object statusCode);

  /// No description provided for @serverReturnedAnErrorValue.
  ///
  /// In en, this message translates to:
  /// **'Server returned an error ({value}).'**
  String serverReturnedAnErrorValue(Object value);

  /// No description provided for @requestWasCancelled.
  ///
  /// In en, this message translates to:
  /// **'Request was cancelled.'**
  String get requestWasCancelled;

  /// No description provided for @sslCertificateCouldNotBeValidated.
  ///
  /// In en, this message translates to:
  /// **'SSL certificate could not be validated.'**
  String get sslCertificateCouldNotBeValidated;

  /// No description provided for @noInternetConnectionPleaseVerifyYour.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Please verify your network.'**
  String get noInternetConnectionPleaseVerifyYour;

  /// No description provided for @connectionFailedPleaseCheckYourInternet.
  ///
  /// In en, this message translates to:
  /// **'Connection failed. Please check your internet connection.'**
  String get connectionFailedPleaseCheckYourInternet;

  /// No description provided for @loanRepayLoanLoanidAmount.
  ///
  /// In en, this message translates to:
  /// **'Loan Repay (Loan #{loanId}: ৳{amount})'**
  String loanRepayLoanLoanidAmount(Object loanId, Object amount);

  /// No description provided for @savingsDepositAccAccountidAmount.
  ///
  /// In en, this message translates to:
  /// **'Savings Deposit (Acc #{accountId}: ৳{amount})'**
  String savingsDepositAccAccountidAmount(Object accountId, Object amount);

  /// No description provided for @openingBalance.
  ///
  /// In en, this message translates to:
  /// **'Opening Balance (৳)'**
  String get openingBalance;

  /// No description provided for @minDeposit2.
  ///
  /// In en, this message translates to:
  /// **'Min Deposit (৳)'**
  String get minDeposit2;

  /// No description provided for @expectedDeposit3.
  ///
  /// In en, this message translates to:
  /// **'Expected Deposit (৳)'**
  String get expectedDeposit3;

  /// No description provided for @fixedAmount.
  ///
  /// In en, this message translates to:
  /// **'Fixed Amount (৳)'**
  String get fixedAmount;

  /// No description provided for @fixedInterest.
  ///
  /// In en, this message translates to:
  /// **'Fixed Interest (৳) *'**
  String get fixedInterest;

  /// No description provided for @amount2.
  ///
  /// In en, this message translates to:
  /// **'Amount (৳) *'**
  String get amount2;

  /// No description provided for @installmentAmount.
  ///
  /// In en, this message translates to:
  /// **'Installment Amount (৳)'**
  String get installmentAmount;

  /// No description provided for @nameBnHintRasheda.
  ///
  /// In en, this message translates to:
  /// **'e.g. রাশেদা বেগম'**
  String get nameBnHintRasheda;

  /// No description provided for @nameBnHintRahim.
  ///
  /// In en, this message translates to:
  /// **'e.g. মো: রহিম আলী'**
  String get nameBnHintRahim;

  /// No description provided for @receivedByName.
  ///
  /// In en, this message translates to:
  /// **'Received by: {name}'**
  String receivedByName(Object name);

  /// No description provided for @cashier.
  ///
  /// In en, this message translates to:
  /// **'Cashier'**
  String get cashier;

  /// No description provided for @sessionExpiredPleaseLogInAgain2.
  ///
  /// In en, this message translates to:
  /// **'Session expired. Please log in again.'**
  String get sessionExpiredPleaseLogInAgain2;

  /// No description provided for @enterAValidDepositAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid deposit amount'**
  String get enterAValidDepositAmount;

  /// No description provided for @savingsDepositAccAccountidAmount2.
  ///
  /// In en, this message translates to:
  /// **'Savings deposit (Acc #{accountId}: ৳{amount})'**
  String savingsDepositAccAccountidAmount2(Object accountId, Object amount);

  /// No description provided for @savingsDepositedValue.
  ///
  /// In en, this message translates to:
  /// **'Savings deposited: {value}'**
  String savingsDepositedValue(Object value);

  /// No description provided for @totaldoneDoneFailedcountNotSubmittedCheck.
  ///
  /// In en, this message translates to:
  /// **'{totalDone} done, {failedCount} not submitted. Check the amounts still shown.'**
  String totaldoneDoneFailedcountNotSubmittedCheck(
    Object totalDone,
    Object failedCount,
  );

  /// No description provided for @failedcountCollectionsWereNotSubmittedCheck.
  ///
  /// In en, this message translates to:
  /// **'{failedCount} collections were not submitted. Check the amounts and accounts.'**
  String failedcountCollectionsWereNotSubmittedCheck(Object failedCount);

  /// No description provided for @totaldoneCollectionsDoneOfflinecountSavedOffline.
  ///
  /// In en, this message translates to:
  /// **'{totalDone} collections done ({offlineCount} saved offline)'**
  String totaldoneCollectionsDoneOfflinecountSavedOffline(
    Object totalDone,
    Object offlineCount,
  );

  /// No description provided for @allTotaldoneCollectionsCompletedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'All {totalDone} collections completed successfully!'**
  String allTotaldoneCollectionsCompletedSuccessfully(Object totalDone);

  /// No description provided for @couldNotSubmitCollections.
  ///
  /// In en, this message translates to:
  /// **'Could not submit collections'**
  String get couldNotSubmitCollections;

  /// No description provided for @fieldCollectionSheet.
  ///
  /// In en, this message translates to:
  /// **'Field Collection Sheet'**
  String get fieldCollectionSheet;

  /// No description provided for @selectDate.
  ///
  /// In en, this message translates to:
  /// **'Select date'**
  String get selectDate;

  /// No description provided for @loadingCollectionSheet.
  ///
  /// In en, this message translates to:
  /// **'Loading collection sheet...'**
  String get loadingCollectionSheet;

  /// No description provided for @noSheetEntriesFoundForThe.
  ///
  /// In en, this message translates to:
  /// **'No sheet entries found for the selected date'**
  String get noSheetEntriesFoundForThe;

  /// No description provided for @noRecordsMatchYourSearch.
  ///
  /// In en, this message translates to:
  /// **'No records match your search'**
  String get noRecordsMatchYourSearch;

  /// No description provided for @paidcountTotalcountCollectedValue2.
  ///
  /// In en, this message translates to:
  /// **'{paidCount}/{totalCount} collected ({value}%)'**
  String paidcountTotalcountCollectedValue2(
    Object paidCount,
    Object totalCount,
    Object value,
  );

  /// No description provided for @searchByMemberNameOrAccount.
  ///
  /// In en, this message translates to:
  /// **'Search by member name or account number...'**
  String get searchByMemberNameOrAccount;

  /// No description provided for @installmentAmount2.
  ///
  /// In en, this message translates to:
  /// **'Installment amount'**
  String get installmentAmount2;

  /// No description provided for @totalBalance.
  ///
  /// In en, this message translates to:
  /// **'Total balance'**
  String get totalBalance;

  /// No description provided for @collectedValueFullyPaid.
  ///
  /// In en, this message translates to:
  /// **'Collected {value} • Fully paid'**
  String collectedValueFullyPaid(Object value);

  /// No description provided for @addDeposit.
  ///
  /// In en, this message translates to:
  /// **'+ Add deposit'**
  String get addDeposit;

  /// No description provided for @submittingCollections.
  ///
  /// In en, this message translates to:
  /// **'Submitting collections...'**
  String get submittingCollections;

  /// No description provided for @submitAllDueAtOnceLength.
  ///
  /// In en, this message translates to:
  /// **'Submit all due at once ({length})'**
  String submitAllDueAtOnceLength(Object length);

  /// No description provided for @loanDetails.
  ///
  /// In en, this message translates to:
  /// **'Loan Details'**
  String get loanDetails;

  /// No description provided for @loadingLoanDetails2.
  ///
  /// In en, this message translates to:
  /// **'Loading loan details...'**
  String get loadingLoanDetails2;

  /// No description provided for @couldNotLoadDetailsE.
  ///
  /// In en, this message translates to:
  /// **'Could not load details: {e}'**
  String couldNotLoadDetailsE(Object e);

  /// No description provided for @loanNoLoanno.
  ///
  /// In en, this message translates to:
  /// **'A/C no: {loanNo}'**
  String loanNoLoanno(Object loanNo);

  /// No description provided for @outstandingBalanceCollectable.
  ///
  /// In en, this message translates to:
  /// **'Outstanding balance (collectable)'**
  String get outstandingBalanceCollectable;

  /// No description provided for @installment4.
  ///
  /// In en, this message translates to:
  /// **'Installment'**
  String get installment4;

  /// No description provided for @totalPaid.
  ///
  /// In en, this message translates to:
  /// **'Total paid'**
  String get totalPaid;

  /// No description provided for @repaymentProgress.
  ///
  /// In en, this message translates to:
  /// **'Repayment progress'**
  String get repaymentProgress;

  /// No description provided for @valueRepaid.
  ///
  /// In en, this message translates to:
  /// **'{value}% repaid'**
  String valueRepaid(Object value);

  /// No description provided for @productValue.
  ///
  /// In en, this message translates to:
  /// **'Product: {value}'**
  String productValue(Object value);

  /// No description provided for @repaymentSchedule.
  ///
  /// In en, this message translates to:
  /// **'Repayment Schedule'**
  String get repaymentSchedule;

  /// No description provided for @no2.
  ///
  /// In en, this message translates to:
  /// **'No.'**
  String get no2;

  /// No description provided for @paid2.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get paid2;

  /// No description provided for @loanTransactionsLength.
  ///
  /// In en, this message translates to:
  /// **'Loan transactions ({length})'**
  String loanTransactionsLength(Object length);

  /// No description provided for @couldNotSelectFileE.
  ///
  /// In en, this message translates to:
  /// **'Could not select file: {e}'**
  String couldNotSelectFileE(Object e);

  /// No description provided for @uploadDocumentPhoto.
  ///
  /// In en, this message translates to:
  /// **'Upload document photo'**
  String get uploadDocumentPhoto;

  /// No description provided for @takeAPhotoWithTheCamera.
  ///
  /// In en, this message translates to:
  /// **'Take a photo with the camera'**
  String get takeAPhotoWithTheCamera;

  /// No description provided for @chooseFromGalleryFiles.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery / files'**
  String get chooseFromGalleryFiles;

  /// No description provided for @nationalIdNid.
  ///
  /// In en, this message translates to:
  /// **'National ID (NID)'**
  String get nationalIdNid;

  /// No description provided for @electricityUtilityBill.
  ///
  /// In en, this message translates to:
  /// **'Electricity / utility bill'**
  String get electricityUtilityBill;

  /// No description provided for @loanAgreementStampPaper.
  ///
  /// In en, this message translates to:
  /// **'Loan agreement / stamp paper'**
  String get loanAgreementStampPaper;

  /// No description provided for @proofOfIncome.
  ///
  /// In en, this message translates to:
  /// **'Proof of income'**
  String get proofOfIncome;

  /// No description provided for @guarantorDocument.
  ///
  /// In en, this message translates to:
  /// **'Guarantor document'**
  String get guarantorDocument;

  /// No description provided for @otherDocument.
  ///
  /// In en, this message translates to:
  /// **'Other document'**
  String get otherDocument;

  /// No description provided for @pleaseSelectALoanProduct2.
  ///
  /// In en, this message translates to:
  /// **'Please select a loan product'**
  String get pleaseSelectALoanProduct2;

  /// No description provided for @loanAmountMustBeGreaterThan.
  ///
  /// In en, this message translates to:
  /// **'Loan amount must be greater than 0'**
  String get loanAmountMustBeGreaterThan;

  /// No description provided for @minimumLoanAmountIsValue.
  ///
  /// In en, this message translates to:
  /// **'Minimum loan amount is {value}'**
  String minimumLoanAmountIsValue(Object value);

  /// No description provided for @maximumLoanAmountIsValue.
  ///
  /// In en, this message translates to:
  /// **'Maximum loan amount is {value}'**
  String maximumLoanAmountIsValue(Object value);

  /// No description provided for @numberOfInstallmentsMustBeBetween.
  ///
  /// In en, this message translates to:
  /// **'Number of installments must be between {value} and {value2}'**
  String numberOfInstallmentsMustBeBetween(Object value, Object value2);

  /// No description provided for @pleaseEnterAValidInstallmentAmount2.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid installment amount'**
  String get pleaseEnterAValidInstallmentAmount2;

  /// No description provided for @loanLoannoAppnoApprovedAndDisbursed.
  ///
  /// In en, this message translates to:
  /// **'Loan {loanNo} ({appNo}) approved and disbursed successfully!'**
  String loanLoannoAppnoApprovedAndDisbursed(Object loanNo, Object appNo);

  /// No description provided for @couldNotCompleteTheApplicationE.
  ///
  /// In en, this message translates to:
  /// **'Could not complete the application: {e}'**
  String couldNotCompleteTheApplicationE(Object e);

  /// No description provided for @newLoanApplicationDisbursement.
  ///
  /// In en, this message translates to:
  /// **'New Loan Application & Disbursement'**
  String get newLoanApplicationDisbursement;

  /// No description provided for @createDisburseLoan.
  ///
  /// In en, this message translates to:
  /// **'Create & disburse loan'**
  String get createDisburseLoan;

  /// No description provided for @memberInformation2.
  ///
  /// In en, this message translates to:
  /// **'Member information *'**
  String get memberInformation2;

  /// No description provided for @memberNoSelectedmembernoValue.
  ///
  /// In en, this message translates to:
  /// **'A/C no: {selectedMemberNo}{value}'**
  String memberNoSelectedmembernoValue(Object selectedMemberNo, Object value);

  /// No description provided for @searchByNameMobileOrMember.
  ///
  /// In en, this message translates to:
  /// **'Search by name, mobile or member number...'**
  String get searchByNameMobileOrMember;

  /// No description provided for @errorE.
  ///
  /// In en, this message translates to:
  /// **'Error: {e}'**
  String errorE(Object e);

  /// No description provided for @noActiveMembersFound.
  ///
  /// In en, this message translates to:
  /// **'No active members found'**
  String get noActiveMembersFound;

  /// No description provided for @loanProductScheme.
  ///
  /// In en, this message translates to:
  /// **'Loan product scheme *'**
  String get loanProductScheme;

  /// No description provided for @couldNotLoadProductsE.
  ///
  /// In en, this message translates to:
  /// **'Could not load products: {e}'**
  String couldNotLoadProductsE(Object e);

  /// No description provided for @noActiveLoanProductsFound.
  ///
  /// In en, this message translates to:
  /// **'No active loan products found.'**
  String get noActiveLoanProductsFound;

  /// No description provided for @selectProduct.
  ///
  /// In en, this message translates to:
  /// **'Select product'**
  String get selectProduct;

  /// No description provided for @chooseALoanScheme.
  ///
  /// In en, this message translates to:
  /// **'Choose a loan scheme'**
  String get chooseALoanScheme;

  /// No description provided for @valueFixed.
  ///
  /// In en, this message translates to:
  /// **'৳{value} fixed'**
  String valueFixed(Object value);

  /// No description provided for @pleaseSelectALoanProduct3.
  ///
  /// In en, this message translates to:
  /// **'Please select a loan product'**
  String get pleaseSelectALoanProduct3;

  /// No description provided for @valueFixed2.
  ///
  /// In en, this message translates to:
  /// **'৳{value} (fixed)'**
  String valueFixed2(Object value);

  /// No description provided for @valueValue2Value3Installments.
  ///
  /// In en, this message translates to:
  /// **'{value} ({value2}-{value3} installments)'**
  String valueValue2Value3Installments(
    Object value,
    Object value2,
    Object value3,
  );

  /// No description provided for @day.
  ///
  /// In en, this message translates to:
  /// **'day'**
  String get day;

  /// No description provided for @week.
  ///
  /// In en, this message translates to:
  /// **'week'**
  String get week;

  /// No description provided for @month.
  ///
  /// In en, this message translates to:
  /// **'month'**
  String get month;

  /// No description provided for @loanAmountProfitCalculation.
  ///
  /// In en, this message translates to:
  /// **'Loan amount & profit calculation *'**
  String get loanAmountProfitCalculation;

  /// No description provided for @profitInterestType.
  ///
  /// In en, this message translates to:
  /// **'Profit / interest type *'**
  String get profitInterestType;

  /// No description provided for @fixedAmount2.
  ///
  /// In en, this message translates to:
  /// **'Fixed amount (৳)'**
  String get fixedAmount2;

  /// No description provided for @interestRate2.
  ///
  /// In en, this message translates to:
  /// **'Interest rate (%) *'**
  String get interestRate2;

  /// No description provided for @eG100.
  ///
  /// In en, this message translates to:
  /// **'e.g. 10.0'**
  String get eG100;

  /// No description provided for @fixedInterestAmount.
  ///
  /// In en, this message translates to:
  /// **'Fixed interest amount (৳) *'**
  String get fixedInterestAmount;

  /// No description provided for @eG50000.
  ///
  /// In en, this message translates to:
  /// **'e.g. 500.00'**
  String get eG50000;

  /// No description provided for @requestedLoanAmount.
  ///
  /// In en, this message translates to:
  /// **'Requested loan amount *'**
  String get requestedLoanAmount;

  /// No description provided for @amountIsRequired.
  ///
  /// In en, this message translates to:
  /// **'Amount is required'**
  String get amountIsRequired;

  /// No description provided for @termInstallments.
  ///
  /// In en, this message translates to:
  /// **'Term (installments) *'**
  String get termInstallments;

  /// No description provided for @installmentsAreRequired.
  ///
  /// In en, this message translates to:
  /// **'Installments are required'**
  String get installmentsAreRequired;

  /// No description provided for @enterAValidNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid number'**
  String get enterAValidNumber;

  /// No description provided for @amountPerInstallmentCanBeSet.
  ///
  /// In en, this message translates to:
  /// **'Amount per installment (can be set manually) *'**
  String get amountPerInstallmentCanBeSet;

  /// No description provided for @auto.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get auto;

  /// No description provided for @calculatedAutomatically.
  ///
  /// In en, this message translates to:
  /// **'Calculated automatically'**
  String get calculatedAutomatically;

  /// No description provided for @theFieldOfficerCanChangeThis.
  ///
  /// In en, this message translates to:
  /// **'The field officer can change this installment amount manually if needed'**
  String get theFieldOfficerCanChangeThis;

  /// No description provided for @installmentAmountIsRequired.
  ///
  /// In en, this message translates to:
  /// **'Installment amount is required'**
  String get installmentAmountIsRequired;

  /// No description provided for @enterAValidInstallmentAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid installment amount'**
  String get enterAValidInstallmentAmount;

  /// No description provided for @totalRepayable.
  ///
  /// In en, this message translates to:
  /// **'Total repayable'**
  String get totalRepayable;

  /// No description provided for @fixedProfitInterest.
  ///
  /// In en, this message translates to:
  /// **'Fixed profit / interest'**
  String get fixedProfitInterest;

  /// No description provided for @profitInterestValue.
  ///
  /// In en, this message translates to:
  /// **'Profit / interest ({value}%)'**
  String profitInterestValue(Object value);

  /// No description provided for @installmentAmountPerFreqlabel.
  ///
  /// In en, this message translates to:
  /// **'Installment amount per {freqLabel}'**
  String installmentAmountPerFreqlabel(Object freqLabel);

  /// No description provided for @datesPaymentMethod.
  ///
  /// In en, this message translates to:
  /// **'Dates & payment method *'**
  String get datesPaymentMethod;

  /// No description provided for @applicationDate2.
  ///
  /// In en, this message translates to:
  /// **'Application date'**
  String get applicationDate2;

  /// No description provided for @disbursementDate.
  ///
  /// In en, this message translates to:
  /// **'Disbursement date'**
  String get disbursementDate;

  /// No description provided for @firstInstallmentDate.
  ///
  /// In en, this message translates to:
  /// **'First installment date'**
  String get firstInstallmentDate;

  /// No description provided for @paymentMethod2.
  ///
  /// In en, this message translates to:
  /// **'Payment method *'**
  String get paymentMethod2;

  /// No description provided for @cash2.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get cash2;

  /// No description provided for @bankTransfer.
  ///
  /// In en, this message translates to:
  /// **'Bank transfer'**
  String get bankTransfer;

  /// No description provided for @bkash.
  ///
  /// In en, this message translates to:
  /// **'bKash'**
  String get bkash;

  /// No description provided for @nagad.
  ///
  /// In en, this message translates to:
  /// **'Nagad'**
  String get nagad;

  /// No description provided for @guarantorsOptional.
  ///
  /// In en, this message translates to:
  /// **'Guarantors (optional)'**
  String get guarantorsOptional;

  /// No description provided for @add2.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add2;

  /// No description provided for @noGuarantorsAddedYetTapAdd.
  ///
  /// In en, this message translates to:
  /// **'No guarantors added yet. Tap \"Add guarantor\" if needed.'**
  String get noGuarantorsAddedYetTapAdd;

  /// No description provided for @guarantorValue.
  ///
  /// In en, this message translates to:
  /// **'Guarantor #{value}'**
  String guarantorValue(Object value);

  /// No description provided for @fullName2.
  ///
  /// In en, this message translates to:
  /// **'Full name *'**
  String get fullName2;

  /// No description provided for @guarantorSName.
  ///
  /// In en, this message translates to:
  /// **'Guarantor\'s name'**
  String get guarantorSName;

  /// No description provided for @eGBrotherUncleNeighbour.
  ///
  /// In en, this message translates to:
  /// **'e.g. brother, uncle, neighbour'**
  String get eGBrotherUncleNeighbour;

  /// No description provided for @mobileNumber2.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get mobileNumber2;

  /// No description provided for @n01xxxxxxxxx.
  ///
  /// In en, this message translates to:
  /// **'01XXXXXXXXX'**
  String get n01xxxxxxxxx;

  /// No description provided for @nidNumber2.
  ///
  /// In en, this message translates to:
  /// **'NID number'**
  String get nidNumber2;

  /// No description provided for @loanDocumentsOptional.
  ///
  /// In en, this message translates to:
  /// **'Loan documents (optional)'**
  String get loanDocumentsOptional;

  /// No description provided for @noFilesAttachedYetTapAdd.
  ///
  /// In en, this message translates to:
  /// **'No files attached yet. Tap \"Add document\" to upload a photo of the NID, agreement or bill.'**
  String get noFilesAttachedYetTapAdd;

  /// No description provided for @documentValue.
  ///
  /// In en, this message translates to:
  /// **'Document #{value}'**
  String documentValue(Object value);

  /// No description provided for @documentType.
  ///
  /// In en, this message translates to:
  /// **'Document type'**
  String get documentType;

  /// No description provided for @documentTitleOptional.
  ///
  /// In en, this message translates to:
  /// **'Document title (optional)'**
  String get documentTitleOptional;

  /// No description provided for @eGFrontSideOfApplicant.
  ///
  /// In en, this message translates to:
  /// **'e.g. Front side of applicant\'s NID'**
  String get eGFrontSideOfApplicant;

  /// No description provided for @fileAttachedTapToChange.
  ///
  /// In en, this message translates to:
  /// **'File attached • Tap to change'**
  String get fileAttachedTapToChange;

  /// No description provided for @tapToTakeAPhotoOr.
  ///
  /// In en, this message translates to:
  /// **'Tap to take a photo or choose a file'**
  String get tapToTakeAPhotoOr;

  /// No description provided for @purposeRemarks.
  ///
  /// In en, this message translates to:
  /// **'Purpose & remarks'**
  String get purposeRemarks;

  /// No description provided for @purposeOfTheLoan.
  ///
  /// In en, this message translates to:
  /// **'Purpose of the loan'**
  String get purposeOfTheLoan;

  /// No description provided for @eGGroceryShopLivestockFarming.
  ///
  /// In en, this message translates to:
  /// **'e.g. grocery shop, livestock, farming'**
  String get eGGroceryShopLivestockFarming;

  /// No description provided for @additionalRemarksNotes.
  ///
  /// In en, this message translates to:
  /// **'Additional remarks / notes'**
  String get additionalRemarksNotes;

  /// No description provided for @writeAnySpecialInformationAboutThis.
  ///
  /// In en, this message translates to:
  /// **'Write any special information about this application...'**
  String get writeAnySpecialInformationAboutThis;

  /// No description provided for @couldNotSelectPhotoE.
  ///
  /// In en, this message translates to:
  /// **'Could not select photo: {e}'**
  String couldNotSelectPhotoE(Object e);

  /// No description provided for @n1017DigitNid.
  ///
  /// In en, this message translates to:
  /// **'10/17 digit NID'**
  String get n1017DigitNid;

  /// No description provided for @memberProfile.
  ///
  /// In en, this message translates to:
  /// **'Member Profile'**
  String get memberProfile;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get editProfile;

  /// No description provided for @loadingMemberDetails.
  ///
  /// In en, this message translates to:
  /// **'Loading member details...'**
  String get loadingMemberDetails;

  /// No description provided for @couldNotLoadDetailsE2.
  ///
  /// In en, this message translates to:
  /// **'Could not load details: {e}'**
  String couldNotLoadDetailsE2(Object e);

  /// No description provided for @editProfile2.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get editProfile2;

  /// No description provided for @totalSavings2.
  ///
  /// In en, this message translates to:
  /// **'Total savings'**
  String get totalSavings2;

  /// No description provided for @outstandingLoanBalance.
  ///
  /// In en, this message translates to:
  /// **'Outstanding loan balance'**
  String get outstandingLoanBalance;

  /// No description provided for @personalInformation.
  ///
  /// In en, this message translates to:
  /// **'Personal information'**
  String get personalInformation;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @nameInBangla2.
  ///
  /// In en, this message translates to:
  /// **'Name in Bangla'**
  String get nameInBangla2;

  /// No description provided for @notProvided.
  ///
  /// In en, this message translates to:
  /// **'Not provided'**
  String get notProvided;

  /// No description provided for @dateOfBirth2.
  ///
  /// In en, this message translates to:
  /// **'Date of birth'**
  String get dateOfBirth2;

  /// No description provided for @fatherSHusbandSName.
  ///
  /// In en, this message translates to:
  /// **'Father\'s / husband\'s name'**
  String get fatherSHusbandSName;

  /// No description provided for @address2.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get address2;

  /// No description provided for @somitiArea.
  ///
  /// In en, this message translates to:
  /// **'Somiti / area'**
  String get somitiArea;

  /// No description provided for @assignedOfficer.
  ///
  /// In en, this message translates to:
  /// **'Assigned officer'**
  String get assignedOfficer;

  /// No description provided for @openSavingsAccount3.
  ///
  /// In en, this message translates to:
  /// **'Open savings account'**
  String get openSavingsAccount3;

  /// No description provided for @loanApplication.
  ///
  /// In en, this message translates to:
  /// **'Loan application'**
  String get loanApplication;

  /// No description provided for @savingsAccounts2.
  ///
  /// In en, this message translates to:
  /// **'Savings accounts'**
  String get savingsAccounts2;

  /// No description provided for @lengthActive.
  ///
  /// In en, this message translates to:
  /// **'{length} active'**
  String lengthActive(Object length);

  /// No description provided for @newAccount2.
  ///
  /// In en, this message translates to:
  /// **'New account'**
  String get newAccount2;

  /// No description provided for @noSavingsAccounts.
  ///
  /// In en, this message translates to:
  /// **'No savings accounts'**
  String get noSavingsAccounts;

  /// No description provided for @openANewSavingsAccountFor.
  ///
  /// In en, this message translates to:
  /// **'Open a new savings account for this member'**
  String get openANewSavingsAccountFor;

  /// No description provided for @openAccount.
  ///
  /// In en, this message translates to:
  /// **'Open account'**
  String get openAccount;

  /// No description provided for @savingsScheme2.
  ///
  /// In en, this message translates to:
  /// **'Savings scheme'**
  String get savingsScheme2;

  /// No description provided for @balance2.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get balance2;

  /// No description provided for @loanAccounts2.
  ///
  /// In en, this message translates to:
  /// **'Loan accounts'**
  String get loanAccounts2;

  /// No description provided for @lengthLoans.
  ///
  /// In en, this message translates to:
  /// **'{length} loans'**
  String lengthLoans(Object length);

  /// No description provided for @newLoan.
  ///
  /// In en, this message translates to:
  /// **'New loan'**
  String get newLoan;

  /// No description provided for @noActiveLoans.
  ///
  /// In en, this message translates to:
  /// **'No active loans'**
  String get noActiveLoans;

  /// No description provided for @applyForANewLoanFor.
  ///
  /// In en, this message translates to:
  /// **'Apply for a new loan for this member'**
  String get applyForANewLoanFor;

  /// No description provided for @applyForLoan2.
  ///
  /// In en, this message translates to:
  /// **'Apply for loan'**
  String get applyForLoan2;

  /// No description provided for @loanProduct2.
  ///
  /// In en, this message translates to:
  /// **'Loan product'**
  String get loanProduct2;

  /// No description provided for @outstanding2.
  ///
  /// In en, this message translates to:
  /// **'Outstanding'**
  String get outstanding2;

  /// No description provided for @recentTransactions.
  ///
  /// In en, this message translates to:
  /// **'Recent transactions'**
  String get recentTransactions;

  /// No description provided for @savingsDeposit2.
  ///
  /// In en, this message translates to:
  /// **'Savings deposit'**
  String get savingsDeposit2;

  /// No description provided for @loanInstallment.
  ///
  /// In en, this message translates to:
  /// **'Loan installment'**
  String get loanInstallment;

  /// No description provided for @savingsWithdrawal.
  ///
  /// In en, this message translates to:
  /// **'Savings withdrawal'**
  String get savingsWithdrawal;

  /// No description provided for @memberProfilePhoto.
  ///
  /// In en, this message translates to:
  /// **'Member profile photo'**
  String get memberProfilePhoto;

  /// No description provided for @chooseFromGallery2.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get chooseFromGallery2;

  /// No description provided for @discardSelectedPhoto.
  ///
  /// In en, this message translates to:
  /// **'Discard selected photo'**
  String get discardSelectedPhoto;

  /// No description provided for @memberProfileUpdatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Member profile updated successfully'**
  String get memberProfileUpdatedSuccessfully;

  /// No description provided for @couldNotUpdateE.
  ///
  /// In en, this message translates to:
  /// **'Could not update: {e}'**
  String couldNotUpdateE(Object e);

  /// No description provided for @nameEdit.
  ///
  /// In en, this message translates to:
  /// **'{name} - Edit'**
  String nameEdit(Object name);

  /// No description provided for @save2.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save2;

  /// No description provided for @memberNoMemberno.
  ///
  /// In en, this message translates to:
  /// **'A/C no: {memberNo}'**
  String memberNoMemberno(Object memberNo);

  /// No description provided for @somitiAreaValue.
  ///
  /// In en, this message translates to:
  /// **'Somiti / area: {value}'**
  String somitiAreaValue(Object value);

  /// No description provided for @basicInformation2.
  ///
  /// In en, this message translates to:
  /// **'Basic information'**
  String get basicInformation2;

  /// No description provided for @fullNameEnglish2.
  ///
  /// In en, this message translates to:
  /// **'Full name (English) *'**
  String get fullNameEnglish2;

  /// No description provided for @enterTheMemberSName.
  ///
  /// In en, this message translates to:
  /// **'Enter the member\'s name'**
  String get enterTheMemberSName;

  /// No description provided for @nameIsRequired3.
  ///
  /// In en, this message translates to:
  /// **'Name is required'**
  String get nameIsRequired3;

  /// No description provided for @nameBangla.
  ///
  /// In en, this message translates to:
  /// **'Name (Bangla)'**
  String get nameBangla;

  /// No description provided for @enterNameInBangla.
  ///
  /// In en, this message translates to:
  /// **'Enter name in Bangla'**
  String get enterNameInBangla;

  /// No description provided for @selectDateOfBirth.
  ///
  /// In en, this message translates to:
  /// **'Select date of birth'**
  String get selectDateOfBirth;

  /// No description provided for @contactId.
  ///
  /// In en, this message translates to:
  /// **'Contact & ID'**
  String get contactId;

  /// No description provided for @enterNationalIdNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter national ID number'**
  String get enterNationalIdNumber;

  /// No description provided for @eGBusinessTeachingFarming.
  ///
  /// In en, this message translates to:
  /// **'e.g. business, teaching, farming'**
  String get eGBusinessTeachingFarming;

  /// No description provided for @villagePostOfficeUpazilaDistrict.
  ///
  /// In en, this message translates to:
  /// **'Village, post office, upazila, district'**
  String get villagePostOfficeUpazilaDistrict;

  /// No description provided for @familyInformationRemarks.
  ///
  /// In en, this message translates to:
  /// **'Family information & remarks'**
  String get familyInformationRemarks;

  /// No description provided for @enterFatherSOrHusbandS.
  ///
  /// In en, this message translates to:
  /// **'Enter father\'s or husband\'s name'**
  String get enterFatherSOrHusbandS;

  /// No description provided for @motherSName.
  ///
  /// In en, this message translates to:
  /// **'Mother\'s name'**
  String get motherSName;

  /// No description provided for @enterMotherSName.
  ///
  /// In en, this message translates to:
  /// **'Enter mother\'s name'**
  String get enterMotherSName;

  /// No description provided for @remarksNotes.
  ///
  /// In en, this message translates to:
  /// **'Remarks / notes'**
  String get remarksNotes;

  /// No description provided for @additionalInformationAboutTheMember.
  ///
  /// In en, this message translates to:
  /// **'Additional information about the member...'**
  String get additionalInformationAboutTheMember;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get saveChanges;

  /// No description provided for @profilePhoto.
  ///
  /// In en, this message translates to:
  /// **'Profile photo'**
  String get profilePhoto;

  /// No description provided for @newPhotoSelected.
  ///
  /// In en, this message translates to:
  /// **'New photo selected'**
  String get newPhotoSelected;

  /// No description provided for @tapToChangePhoto.
  ///
  /// In en, this message translates to:
  /// **'Tap to change photo'**
  String get tapToChangePhoto;

  /// No description provided for @noPhotoUploadedYet.
  ///
  /// In en, this message translates to:
  /// **'No photo uploaded yet'**
  String get noPhotoUploadedYet;

  /// No description provided for @changePhoto2.
  ///
  /// In en, this message translates to:
  /// **'Change photo'**
  String get changePhoto2;

  /// No description provided for @uploadPhoto.
  ///
  /// In en, this message translates to:
  /// **'Upload photo'**
  String get uploadPhoto;

  /// No description provided for @valueFixedValue2.
  ///
  /// In en, this message translates to:
  /// **'৳{value} fixed • ({value2})'**
  String valueFixedValue2(Object value, Object value2);

  /// No description provided for @savingsAccountDetails.
  ///
  /// In en, this message translates to:
  /// **'Savings Account Details'**
  String get savingsAccountDetails;

  /// No description provided for @loadingAccountDetails.
  ///
  /// In en, this message translates to:
  /// **'Loading account details...'**
  String get loadingAccountDetails;

  /// No description provided for @accountNoAccountno.
  ///
  /// In en, this message translates to:
  /// **'Account no: {accountNo}'**
  String accountNoAccountno(Object accountNo);

  /// No description provided for @currentSavingsBalance.
  ///
  /// In en, this message translates to:
  /// **'Current savings balance'**
  String get currentSavingsBalance;

  /// No description provided for @minimumDeposit.
  ///
  /// In en, this message translates to:
  /// **'Minimum deposit'**
  String get minimumDeposit;

  /// No description provided for @scheme.
  ///
  /// In en, this message translates to:
  /// **'Scheme'**
  String get scheme;

  /// No description provided for @accountInformation.
  ///
  /// In en, this message translates to:
  /// **'Account information'**
  String get accountInformation;

  /// No description provided for @memberNumber.
  ///
  /// In en, this message translates to:
  /// **'Member number'**
  String get memberNumber;

  /// No description provided for @accountOpeningDate.
  ///
  /// In en, this message translates to:
  /// **'Account opening date'**
  String get accountOpeningDate;

  /// No description provided for @openingBalance2.
  ///
  /// In en, this message translates to:
  /// **'Opening balance'**
  String get openingBalance2;

  /// No description provided for @lengthTransactions.
  ///
  /// In en, this message translates to:
  /// **'{length} transactions'**
  String lengthTransactions(Object length);

  /// No description provided for @noTransactionsFound.
  ///
  /// In en, this message translates to:
  /// **'No transactions found'**
  String get noTransactionsFound;

  /// No description provided for @accountOpeningFee.
  ///
  /// In en, this message translates to:
  /// **'Account opening fee'**
  String get accountOpeningFee;

  /// No description provided for @statusValue.
  ///
  /// In en, this message translates to:
  /// **'Status: {value}'**
  String statusValue(Object value);

  /// No description provided for @internetConnectionIsOn.
  ///
  /// In en, this message translates to:
  /// **'Internet connection is on.'**
  String get internetConnectionIsOn;

  /// No description provided for @noConnectionToTheServerOffline.
  ///
  /// In en, this message translates to:
  /// **'No connection to the server (offline)'**
  String get noConnectionToTheServerOffline;

  /// No description provided for @syncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing...'**
  String get syncing;

  /// No description provided for @offlineModeCouldNotReachThe.
  ///
  /// In en, this message translates to:
  /// **'Offline mode: could not reach the server.'**
  String get offlineModeCouldNotReachThe;

  /// No description provided for @offlinePendingcount.
  ///
  /// In en, this message translates to:
  /// **'Offline ({pendingCount})'**
  String offlinePendingcount(Object pendingCount);

  /// No description provided for @offline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get offline;

  /// No description provided for @syncPendingcount.
  ///
  /// In en, this message translates to:
  /// **'Sync ({pendingCount})'**
  String syncPendingcount(Object pendingCount);

  /// No description provided for @workingOfflinePendingcountCollectionsWaitingTo.
  ///
  /// In en, this message translates to:
  /// **'Working offline • {pendingCount} collections waiting to sync (tap to view)'**
  String workingOfflinePendingcountCollectionsWaitingTo(Object pendingCount);

  /// No description provided for @workingOfflineDataWillBeSaved.
  ///
  /// In en, this message translates to:
  /// **'Working offline • data will be saved safely on this device'**
  String get workingOfflineDataWillBeSaved;

  /// No description provided for @check.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get check;

  /// No description provided for @syncingOfflineCollectionsToTheServer.
  ///
  /// In en, this message translates to:
  /// **'Syncing offline collections to the server...'**
  String get syncingOfflineCollectionsToTheServer;

  /// No description provided for @pendingcountOfflineTransactionsReadyToSync.
  ///
  /// In en, this message translates to:
  /// **'{pendingCount} offline transactions ready to sync (view list)'**
  String pendingcountOfflineTransactionsReadyToSync(Object pendingCount);

  /// No description provided for @syncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get syncNow;

  /// No description provided for @offlineModeNoInternetPendingcountSaved.
  ///
  /// In en, this message translates to:
  /// **'Offline mode • no internet ({pendingCount} saved • will sync automatically)'**
  String offlineModeNoInternetPendingcountSaved(Object pendingCount);

  /// No description provided for @offlineModeNoInternetConnectionTo.
  ///
  /// In en, this message translates to:
  /// **'Offline mode • no internet connection to the server'**
  String get offlineModeNoInternetConnectionTo;

  /// No description provided for @syncingDataToTheServerPendingcount.
  ///
  /// In en, this message translates to:
  /// **'Syncing data to the server... ({pendingCount} left)'**
  String syncingDataToTheServerPendingcount(Object pendingCount);

  /// No description provided for @syncingPendingcountOfflineItems.
  ///
  /// In en, this message translates to:
  /// **'Syncing {pendingCount} offline items...'**
  String syncingPendingcountOfflineItems(Object pendingCount);

  /// No description provided for @retry2.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry2;

  /// No description provided for @pendingcount.
  ///
  /// In en, this message translates to:
  /// **'{pendingCount}'**
  String pendingcount(Object pendingCount);

  /// No description provided for @syncFailedE.
  ///
  /// In en, this message translates to:
  /// **'Sync failed: {e}'**
  String syncFailedE(Object e);

  /// No description provided for @offlineCollections.
  ///
  /// In en, this message translates to:
  /// **'Offline collections'**
  String get offlineCollections;

  /// No description provided for @lengthTransactionsWaitingToSyncTo.
  ///
  /// In en, this message translates to:
  /// **'{length} transactions waiting to sync to the server'**
  String lengthTransactionsWaitingToSyncTo(Object length);

  /// No description provided for @noOfflineTransactionsWaiting.
  ///
  /// In en, this message translates to:
  /// **'No offline transactions waiting'**
  String get noOfflineTransactionsWaiting;

  /// No description provided for @allTransactionsAreSavedOnThe.
  ///
  /// In en, this message translates to:
  /// **'All transactions are saved on the server.'**
  String get allTransactionsAreSavedOnThe;

  /// No description provided for @todaySCollection.
  ///
  /// In en, this message translates to:
  /// **'Today\'s collection'**
  String get todaySCollection;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @doYouWantToDeleteThis.
  ///
  /// In en, this message translates to:
  /// **'Do you want to delete this offline transaction?'**
  String get doYouWantToDeleteThis;

  /// No description provided for @no3.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no3;

  /// No description provided for @couldNotReachTheServer.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the server.'**
  String get couldNotReachTheServer;

  /// No description provided for @checkConnection.
  ///
  /// In en, this message translates to:
  /// **'Check connection'**
  String get checkConnection;

  /// No description provided for @syncNowLength.
  ///
  /// In en, this message translates to:
  /// **'Sync now ({length})'**
  String syncNowLength(Object length);

  /// No description provided for @syncIsAlreadyInProgress.
  ///
  /// In en, this message translates to:
  /// **'Sync is already in progress...'**
  String get syncIsAlreadyInProgress;

  /// No description provided for @noOfflineTransactionsToSync.
  ///
  /// In en, this message translates to:
  /// **'No offline transactions to sync.'**
  String get noOfflineTransactionsToSync;

  /// No description provided for @noInternetConnectionCheckYourConnection.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Check your connection and try again.'**
  String get noInternetConnectionCheckYourConnection;

  /// No description provided for @syncNotCompletedYourTransactionsAre.
  ///
  /// In en, this message translates to:
  /// **'Sync not completed. Your transactions are saved and will be retried later.'**
  String get syncNotCompletedYourTransactionsAre;

  /// No description provided for @syncNotCompletedItWillBe.
  ///
  /// In en, this message translates to:
  /// **'Sync not completed. It will be retried later.'**
  String get syncNotCompletedItWillBe;

  /// No description provided for @lostConnectionToTheServer.
  ///
  /// In en, this message translates to:
  /// **'Lost connection to the server.'**
  String get lostConnectionToTheServer;

  /// No description provided for @syncedcountCollectionsSyncedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'{syncedCount} collections synced successfully!'**
  String syncedcountCollectionsSyncedSuccessfully(Object syncedCount);

  /// No description provided for @syncedcountSyncedFailedcountFailedValue.
  ///
  /// In en, this message translates to:
  /// **'{syncedCount} synced, {failedCount} failed ({value})'**
  String syncedcountSyncedFailedcountFailedValue(
    Object syncedCount,
    Object failedCount,
    Object value,
  );

  /// No description provided for @syncFailedValue.
  ///
  /// In en, this message translates to:
  /// **'Sync failed: {value}'**
  String syncFailedValue(Object value);

  /// No description provided for @syncToTheServerCompleted.
  ///
  /// In en, this message translates to:
  /// **'Sync to the server completed.'**
  String get syncToTheServerCompleted;

  /// No description provided for @syncedcountSyncedFailedcountFailedFirsterrormsg.
  ///
  /// In en, this message translates to:
  /// **'{syncedCount} synced, {failedCount} failed ({firstErrorMsg})'**
  String syncedcountSyncedFailedcountFailedFirsterrormsg(
    Object syncedCount,
    Object failedCount,
    Object firstErrorMsg,
  );

  /// No description provided for @nothingFoundToSync.
  ///
  /// In en, this message translates to:
  /// **'Nothing found to sync.'**
  String get nothingFoundToSync;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get errorGeneric;

  /// No description provided for @serverErrorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Server error'**
  String get serverErrorGeneric;

  /// No description provided for @acShort.
  ///
  /// In en, this message translates to:
  /// **'A/C'**
  String get acShort;

  /// No description provided for @newAccountOption.
  ///
  /// In en, this message translates to:
  /// **'+ New account'**
  String get newAccountOption;

  /// No description provided for @newAccountNextNo.
  ///
  /// In en, this message translates to:
  /// **'+ New account (next: {no})'**
  String newAccountNextNo(Object no);

  /// No description provided for @accountHasActiveLoan.
  ///
  /// In en, this message translates to:
  /// **'has an active loan'**
  String get accountHasActiveLoan;

  /// No description provided for @sharedAccountHint.
  ///
  /// In en, this message translates to:
  /// **'Savings and loans can share one account number.'**
  String get sharedAccountHint;

  /// No description provided for @accountListLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load accounts; a new account will be opened.'**
  String get accountListLoadFailed;

  /// No description provided for @accountNoChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking...'**
  String get accountNoChecking;

  /// No description provided for @accountNoNextFree.
  ///
  /// In en, this message translates to:
  /// **'next free number'**
  String get accountNoNextFree;

  /// No description provided for @accountNoAvailable.
  ///
  /// In en, this message translates to:
  /// **'available'**
  String get accountNoAvailable;

  /// No description provided for @accountNoTaken.
  ///
  /// In en, this message translates to:
  /// **'already used in this area'**
  String get accountNoTaken;

  /// No description provided for @newAccountNoLabel.
  ///
  /// In en, this message translates to:
  /// **'New account no'**
  String get newAccountNoLabel;

  /// No description provided for @newAccountNoHelp.
  ///
  /// In en, this message translates to:
  /// **'Filled with the next free number. Change it only to keep a paper passbook number.'**
  String get newAccountNoHelp;

  /// No description provided for @drawerMembersAndAccounts.
  ///
  /// In en, this message translates to:
  /// **'Members & Accounts'**
  String get drawerMembersAndAccounts;

  /// No description provided for @drawerOpenNew.
  ///
  /// In en, this message translates to:
  /// **'Open New'**
  String get drawerOpenNew;

  /// No description provided for @drawerSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get drawerSettings;

  /// No description provided for @drawerDarkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark Mode'**
  String get drawerDarkMode;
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
