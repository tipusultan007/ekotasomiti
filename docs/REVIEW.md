# Project Review — Issues, Fixes & Roadmap

_Reviewed: 2026-12-12 · Scope: Laravel web panel + API, Flutter field app._

Overall the project is feature-complete against the outline and already has good foundations:
service-layer money logic in DB transactions, row-locked number sequences, audit logging,
area scoping for officers, double-submit protection on web forms, offline collection on mobile,
and full Bengali localization. The items below are what stands between it and a robust
production rollout.

---

## ✅ Fixed in this pass

| # | Area | Problem | Fix |
|---|---|---|---|
| 1 | Mobile ↔ API | **Duplicate collections on flaky networks.** If `/collection/sync` timed out after the server committed, the app fell back to individual POSTs and posted everything again. `local_id` was the Hive auto-increment key (not unique). | Client generates a random `local_id` per queued item, retries only the batch (no individual fallback except 404/405). Server stores `offline:<local_id>` as the transaction `reference`, locks per item, and returns the existing transaction with `duplicate: true`. Test: `tests/Feature/CollectionSyncIdempotencyTest.php`. |
| 2 | Mobile | Expired/revoked token left the officer on screens that failed with errors. | Dio interceptor detects 401 → clears token → login screen with a message. Offline queue is preserved. |
| 3 | Security | `/storage-link` was public: anyone could trigger an Artisan command. | Requires login + `super_admin`. |
| 4 | Web | Submit buttons re-enabled after 8 s → a slow server allowed a second deposit/repayment post. | Raised to 30 s; buttons reset correctly on browser back (bfcache). |
| 5 | Mobile UX | No protection against typos such as an extra zero in the amount. | `confirmUnusualAmount()` asks for confirmation only when amount > 3× expected/due (normal collections stay one-tap). |
| 6 | Web UX | Small usability gaps. | `/` focuses member search; success alerts auto-dismiss after 6 s (errors persist); search box has an aria-label. |
| 7 | Docs | README was the Laravel boilerplate. | New README + `docs/` (setup, architecture, API, user guide, this review). |
| 8 | Mobile ↔ API | **Mobile token storage & lifetime.** Sanctum token was stored in plain Hive with `expiration => null`. | Migrated to `flutter_secure_storage` (`TokenStorage`) with per-device token names, 30-day Sanctum expiry (`SANCTUM_TOKEN_EXPIRATION`), auto-revocation on user deactivation/password change, and admin device revocation on `users/{user}/edit`. Test: `tests/Feature/MobileTokenTest.php`. |
| 9 | Web | **Web financial forms were only protected client-side.** | Added `@idempotencyKey` hidden UUID field to all web financial forms and `EnsureIdempotentSubmission` middleware backed by `idempotency_keys` unique constraint (releases keys on validation/business failure). Test: `tests/Feature/WebFormIdempotencyTest.php`. |
| 10 | Tests & CI | **7 failing feature tests & no CI.** Stale English locale assumptions and outdated `/savings/accounts` redirect assertions. | Set `app()->setLocale('en')` in `TestCase::setUp()`, updated redirect assertions in `SavingsAccountCreateTest` and `WorkflowTest`, and added `.github/workflows/tests.yml` (Laravel PHPUnit + Flutter analyze). |
| 11 | Mobile | **API host was hard-coded** in `api_endpoints.dart`. | Added `--dart-define=APP_ENV=…` and `--dart-define=API_HOST=…` support with startup `ApiEndpoints.assertConfigured()` guard so non-prod builds cannot run without an explicit non-prod host. |
| 12 | Translations | `lang/bn.json` had 112 duplicate keys and typo `"Loan Collection": "ঋন কালেকশন"`. | De-duplicated `lang/bn.json` (1,138 unique keys) and fixed `"Loan Collection"` → `"ঋণ কালেকশন"`. |
| 13 | Dependencies | Both `barryvdh/laravel-dompdf` and `mpdf/mpdf` were present. | Removed `barryvdh/laravel-dompdf`, `config/dompdf.php`, and unused `Pdf` facade imports; standardized on `PdfService` (mPDF). |
| 14 | Maintainability | `Collection\CollectionController` and `Api\CollectionController` duplicated sheet queries & row builders. | Extracted `App\Services\CollectionSheetService` shared by both controllers. |
| 15 | Performance | `ReportController` loaded unpaginated `->get()` collections and N+1 queries. | Paginated `members`, `collections` (SQL `UNION ALL`), and `cash`; replaced heavy `savings`/`loans`/`officers` loads with SQL `GROUP BY` aggregates; added `streamCsv()` using `lazy(500)`; cached `buildSummary()`. |
| 16 | Flutter routing & tests | Dead `goRouterProvider` in `app.dart`; only default `widget_test.dart`. | Removed unused `goRouterProvider` and imports from `app.dart`; added unit/widget tests for `CurrencyFormatter`, `confirmUnusualAmount`, and `ApiEndpoints`. |
| 17 | Web assets | Bootstrap, jQuery, Select2, SweetAlert2, and Chart.js loaded only from CDNs. | Installed npm packages and bundled CSS (`@vite`) + synchronous IIFE JS (`public/vendor/admin-bundle.js`) with CDN fallback; added `npm ci && npm run build` to CI. |
| 18 | Flutter i18n, theming & architecture (foundation) | `AppStrings` duplicated ARB; no `l10n.yaml` / `darkTheme`; `dashboard_screen.dart`, `loan_application_screen.dart`, `onboarding_screen.dart` held inline providers & API calls. | Added `l10n.yaml` (`flutter gen-l10n`), merged `AppStrings` (125+ keys) into `app_en.arb`/`app_bn.arb`, wired `AppLocalizations` + `context.l10n` in `app.dart` & shared widgets; added `AppTheme.darkTheme` + `AppSemanticColors` `ThemeExtension`; extracted `dashboard_provider.dart`, `DashboardHeroCard`, `DashboardWeeklyChart`, `loan_application_provider.dart`, and `onboarding_repository.dart`. |
| 19 | Mobile ↔ API | **Online collection that timed out could be posted twice.** The app gave up after 10 s, queued the item offline, and the batch posted it again under a new id. The collection sheet's "submit all" also queued validation errors (422), which then failed on every sync. | `local_id` is created before the first attempt and sent with the direct POST; `/collection/savings/deposit` and `/collection/loans/repay` dedupe on it (shared lock with the batch). The bulk path queues only network errors and reports the rest. Test: `CollectionSyncIdempotencyTest::test_direct_deposit_then_queued_retry_does_not_duplicate`. |
| 20 | Flutter tests & cleanup | Default `widget_test.dart` always failed (no `ProviderScope`/Hive); stale `lib/l10n/app_localizations*.dart` copies; unused import; CI didn't run `flutter test`. | Removed the broken test and stale copies, fixed the import, added `flutter test` to CI. |
| 21 | Flutter i18n | 482 `isBn ? … : …` ternaries and ~360 hard-coded Bengali-only strings (snackbars, titles, offline-sync messages) never switched to English. | All moved to `app_en.arb` / `app_bn.arb` (≈750 keys added) and read via `context.l10n`; context-free code (sync service, auth, error handler) uses `lookupAppLocalizations()` with the saved locale. Receipts stay Bengali on purpose (member-facing). |
| 22 | Flutter theming / dark mode | Dark mode was on (`ThemeMode.system`) but ~1,150 hard-coded light colours made screens unreadable on dark phones. | New adaptive `AppPalette` (`context.palette.blue600` …): light values identical to before, mirrored shades in dark mode; `Colors.white` backgrounds → `palette.surface`; dark theme scaffold/surface aligned. Gradients, dark hero cards, receipt and logo keep fixed colours. |

---

## 🔴 High priority (open)

_None — all high-priority items from the initial review have been resolved._

## 🟠 Medium priority (remaining incremental cleanup)

| Area | Issue | Suggestion |
|---|---|---|
| Flutter size | Form step sections inside `onboarding_screen.dart` and `loan_application_screen.dart` are still large (data providers/repositories and dashboard widgets are extracted). | Split remaining form step sections into dedicated step widgets. |

## 🟢 UX improvement ideas

### Web
- **Collection sheet keyboard flow:** Enter moves to the next row's amount (auto-selected), with a sticky totals footer and a "fill all with expected" button.
- **Remember filters** (frequency, date, area, officer) per page in `localStorage`.
- **Small screens:** below 768 px, show wide tables as cards, or use `table-responsive` with a sticky first column.
- **Dashboard:** officer-wise progress bars for today's target, plus one-click links to overdue loans and unreceived settlements.
- **Receipts:** organization logo/header and a QR code that verifies the receipt number.
- **Empty states:** add a call-to-action ("No accounts yet → Open savings account") and breadcrumbs on deep pages.
- **Optional:** an SMS to the member after each collection, which builds trust and reduces disputes.

### Mobile
- **Collection lists:** search-as-you-type, an "unpaid only" filter, and sort by due amount or member number.
- **Sync status:** keep the pending count and last-sync time visible in the app bar (green / amber / red).
- **Unlock:** PIN or biometric quick unlock after the first login.
- **Undo:** an undo snackbar for about 5 s after a collection, or a "request reversal" action.
- **Receipts:** share as an image or PDF, and support Bluetooth thermal printers.
- **Offline sheets:** cache the collection sheet so officers can work offline from the start of the day, and show the "as of" time.
- **Accessibility:** respect the system text size (`textScaler`), use ≥ 48 dp touch targets, and support dark mode.
- **Operations:** a minimum-version / forced-update check endpoint, and crash reporting (Crashlytics or Sentry).

---

## Suggested order of work

1. Fix the failing tests, then add CI
2. Token security (secure storage + expiry + revoke)
3. Web idempotency tokens on financial forms
4. Report pagination / streaming exports
5. Flutter refactor: l10n → theme tokens → split large screens
6. UX ideas above, starting with the collection-sheet keyboard flow and offline sheets
