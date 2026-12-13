class ApiEndpoints {
  ApiEndpoints._();

  /// Build-time environment: `dev`, `staging` or `prod` (default).
  ///
  ///   flutter run   --dart-define=APP_ENV=dev --dart-define=API_HOST=http://10.0.2.2:8000
  ///   flutter build apk --dart-define=APP_ENV=staging --dart-define=API_HOST=https://staging.example.com
  ///   flutter build apk --release            (uses the production host)
  static const String environment = String.fromEnvironment(
    'APP_ENV',
    defaultValue: 'prod',
  );

  static const String _prodHost = 'https://ekota.poddalimited.com';
  //static const String _prodHost = 'http://192.168.0.102:8002';

  /// API host, overridable with `--dart-define=API_HOST=...`.
  /// Non-production builds must supply API_HOST explicitly so a test build
  /// can never post collections to the production server by accident.
  static const String host = String.fromEnvironment(
    'API_HOST',
    defaultValue: environment == 'prod' ? _prodHost : '',
  );

  static const String baseUrl = '$host/api';

  static bool get isProduction => environment == 'prod';

  /// Fails fast at startup when a non-production build has no API_HOST,
  /// or when it points at the production server.
  static void assertConfigured() {
    if (host.isEmpty) {
      throw StateError(
        'API_HOST is not set for APP_ENV=$environment. '
        'Pass --dart-define=API_HOST=https://your-server',
      );
    }
    if (!isProduction && host == _prodHost) {
      throw StateError(
        'APP_ENV=$environment must not use the production API host.',
      );
    }
  }

  static const String login = '/auth/login';
  static const String logout = '/auth/logout';
  static const String me = '/auth/me';
  static const String updateProfile = '/auth/profile';
  static const String updatePassword = '/auth/password';

  static const String dashboard = '/dashboard';
  static const String areas = '/areas';

  static const String members = '/members';
  static const String membersSearch = '/members/search';
  static const String onboarding = '/onboarding';

  static const String savingsPrograms = '/savings/programs';
  static const String savingsAccounts = '/savings/accounts';
  static const String savingsMemberDetails = '/savings/accounts/member-details';
  static const String savingsTransactions = '/savings/transactions';

  static const String loans = '/loans';
  static const String loanProducts = '/loans/products';
  static const String loanApplications = '/loans/applications';
  static const String loanMemberDetails = '/loans/applications/member-details';

  static const String collectionSavings = '/collection/savings';
  static const String collectionLoans = '/collection/loans';
  static const String savingsDeposit = '/collection/savings/deposit';
  static const String loanRepay = '/collection/loans/repay';
  static const String collectionSync = '/collection/sync';

  static const String settlements = '/settlements';
  static const String settlementPreview = '/settlements/preview';

  static const String receipts = '/receipts';

  static const String reportsCollections = '/reports/collections';
  static const String reportsSummary = '/reports/summary';
  static const String reportsSavings = '/reports/savings';
  static const String reportsLoans = '/reports/loans';
  static const String reportsMembers = '/reports/members';
  static const String reportsAreas = '/reports/areas';
  static const String reportsOfficers = '/reports/officers';
  static const String reportsCash = '/reports/cash';
  static const String reportsSheet = '/reports/sheet';
}
