# Architecture

## 1. System overview

```
┌──────────────────────┐        HTTPS (session + CSRF)      ┌───────────────────────────┐
│ Web admin (Blade +   │ ─────────────────────────────────▶ │                           │
│ Bootstrap, jQuery,   │                                    │  Laravel 13 application   │
│ Select2, SweetAlert) │                                    │  ─ Controllers (web/api)  │
└──────────────────────┘                                    │  ─ Policies + permissions │
                                                            │  ─ Services (money logic) │
┌──────────────────────┐   HTTPS /api (Sanctum bearer)      │  ─ AuditLog               │
│ Flutter app          │ ─────────────────────────────────▶ │                           │
│ Riverpod · Dio · Hive│ ◀── JSON (Api\* Resources) ─────── └─────────────┬─────────────┘
│ offline queue        │                                                  │
└──────────────────────┘                                            MySQL (InnoDB)
```

## 2. Code layout

```
app/
  Http/Controllers/
    Admin/        areas, users & field officers, settings, permissions
    Member/       members, documents, nominees, statements
    Savings/      programs, accounts, deposits, withdrawals, receipts
    Loan/         products, applications, loans, repayments, write-off
    Collection/   collection sheets (savings/loans), settlements
    Cash/         cash register, income/expense (+categories), bank accounts
    Fund/         welfare & other funds
    Reports/      all reports + PDF/CSV export
    Api/          mobile endpoints (mirror of the above, scoped to the officer)
  Services/       ALL balance-changing logic lives here (see §4)
  Policies/       per-model authorization
  Models/         Eloquent models (+ AuditLog::record helper)
resources/views/  Blade views, grouped like the controllers
lang/bn.json      Bengali UI strings (English is the key)
flutter_app/lib/
  core/           api client, endpoints, models, Hive boxes, offline sync, theme
  features/       one folder per screen group (auth, dashboard, collection, members, …)
  shared/         helpers (currency, dates, errors, amount guard) and reusable widgets
  l10n/           app_bn.arb / app_en.arb
```

## 3. Roles & permissions

Roles (spatie/laravel-permission): **super_admin, admin, manager, cashier, accountant, field_officer**.
Permissions are seeded in `DatabaseSeeder` (e.g. `manage members`, `make deposits`,
`reverse transactions`, `view reports`) and can be re-assigned in **Settings → Permissions**.

- Field officers only see members/accounts in their **assigned areas** (`User::officerAreaIds()`).
- Staff roles (super_admin, admin, manager, cashier) may use the mobile app; like the website, it shows only their assigned areas if they have any (see Area access).
- The mobile API is guarded by `auth:sanctum` + `field_officer` middleware (`canAccessMobileApp()`).

## Area access

A user with assigned areas (`user_area`) sees and changes only those areas across the whole
site and API, whatever their role; only the super admin is never limited. A field officer with
no areas sees nothing; other roles with no areas see every area (`User::restrictedAreaIds()`).

- `Models\Concerns\ScopedToUserAreas` adds a global scope to every area-linked model (members,
  accounts, savings, loans, applications, transactions, withdrawals, nominees, documents,
  schedules, settlements, areas). Lists, searches, dropdowns and reports are filtered; record
  pages in other areas return 404; saving a record into another area returns 403.
- Code that must see every area (account-number uniqueness) uses
  `withoutGlobalScope('user_areas')`. Raw `DB::table()` queries are not filtered: avoid them
  for area data.
- Officer and user lists use `User::inMyAreas()`; editing a user's areas keeps the areas the
  editor cannot see (`User::syncAreasFrom()`).
- Office-level records with no area (cash register, incomes, expenses, bank, funds with no
  member) stay visible to everyone with the permission.

## 4. Money flow (services)

| Service | Responsibility |
|---|---|
| `SavingsTransactionService` | deposits (with welfare-fund split), withdrawals, reversals, balance-after |
| `LoanDisbursementService` | disbursement, schedule generation, cash-out entry |
| `LoanScheduleService` | installment schedule (flat / reducing, daily/weekly/monthly) |
| `LoanRepaymentService` | records the repayment (+ optional welfare-fund amount on top), allocates it to the oldest unpaid installments first — interest, then principal — and updates the schedule |
| `CashTransactionService` | cash-register entries for every money movement |
| `CashSettlementService` | field-officer cash hand-over to the office |
| `FundService` | fund contributions & disbursements |
| `AccountNumberService` | gap-free, locked sequences for member/account/transaction numbers |

Rules:
1. Controllers never update balances directly; they call a service inside a DB transaction.
2. Transactions are never hard-edited silently: edits/deletes/reversals go through the service
   and are written to `audit_logs`.
3. Every collection also writes a cash-register entry so the daily cash book always balances.

### Member accounts and account numbers

A member's **account** (`accounts` table, the passbook or *khata*) carries the number users see.
Savings accounts, loans and loan applications point to it with `account_id`, so one number can hold
several products, e.g. A/C 00001 = Daily Savings + Weekly Loan.

- Numbers are counted **per area** (`unique(area_id, account_no)`): College Road and Agrabad can
  each have an account 00001. Show the area next to the number where areas are mixed
  (`$account->label`). Numbers are zero-padded to `account_number_length` (default 5).
- `AccountService` opens accounts (row-locked `account_sequences` key `account_area_{id}`), skips
  numbers typed in by hand from paper passbooks, and never reuses a number. Forms pre-fill a new
  account's number with the next free one (`accounts._new_number` on the web, `NewAccountNumberField`
  in the app) and check a typed number live (`accounts.check-number`). An unchanged suggestion is
  sent as `suggested_account_no` and treated as "next free" (`AccountService::manualNumber`), so two
  people opening accounts at once don't collide.
- Rules: one active loan or open application per account; one active savings account per program
  per account; an account is closed by hand (`POST /accounts/{id}/close`) and only when nothing in
  it is active; a member who moves area opens new accounts in the new area.
- `SavingsAccount::account_no` and `Loan::account_no` are accessors that read the account's number.
  `loans.loan_no` stays as the loan's internal unique reference (cash-book entries point to it).
  Members have no number of their own; `Member::account_numbers` lists their active accounts.
- Old numbers are kept for one release in `members.legacy_member_no` and
  `savings_accounts.legacy_account_no`; drop them once the client has checked the new numbers.

## 5. Offline sync (mobile)

```
Officer taps "Collect"
   │  local_id generated first (same id for every retry)
   │  online? ── yes ─▶ POST /collection/savings/deposit | /collection/loans/repay  (with local_id)
   │                      └─ network error ─┐
   └─ no ───────────────────────────────────┴─▶ Hive box `pending_sync`
                                                 { local_id, endpoint, data, title, timestamp }
Connectivity restored / periodic timer / manual "Sync now"
   └─▶ POST /collection/sync  { collections: [ {local_id, type, amount, …} ] }
          server: for each item → lock(officer, local_id)
                                → already posted with reference "offline:<local_id>"? return it (duplicate: true)
                                → else post via service with reference = "offline:<local_id>"
          client: removes items whose result is success; failed ones stay with the error message
```

Why it is duplicate-safe:
- `local_id` is a random, device-generated id stored with the queued item (not the Hive key).
- If the batch request times out after the server committed, the client **keeps** the items
  and retries the same batch later; the server recognises the `local_id` and does not re-post.
- The client falls back to one-by-one POSTs **only** if the server has no batch endpoint (404/405).
- The id is created **before** the first online attempt, so an online POST that timed out after the
  server saved it and was then queued offline is recognised by the batch and not posted again.
- Only network errors (no response / 5xx) are queued; validation errors (422) are shown to the officer.

Session expiry: any 401 from the API clears the token and returns to the login screen;
the offline queue is preserved and syncs after the next login.

## 6. Localization

- Web: `__('English text')` with translations in `lang/bn.json`; locale stored in session
  (`/language/{bn|en}`, `SetLocale` middleware).
- Mobile: every UI string lives in `lib/l10n/app_en.arb` / `app_bn.arb` and is read with
  `context.l10n.<key>` (run `flutter gen-l10n` after editing). Code without a `BuildContext`
  uses `lookupAppLocalizations(Locale(savedLocale))`. Receipts are intentionally Bengali-only.

## 7. Theming

- `AppTheme.lightTheme` / `darkTheme`, following the phone's setting (`ThemeMode.system`).
- Colours come from `context.palette.<token>` (`lib/core/theme/app_palette.dart`): Tailwind-style
  tokens (`slate900`, `blue600`, `emerald50`, `grey300`, `surface`, …) that keep their original
  colour in light mode and switch to a mirrored shade in dark mode. Don't add `Color(0xFF…)`
  literals in screens; add a token instead. Semantic colours: `context.semanticColors`.
