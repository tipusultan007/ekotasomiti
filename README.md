# Ekota Somiti — Co-operative Somiti Management System

A management system for Bangladeshi co-operative somitis (micro-savings & micro-credit
societies). It ships as:

| Part | Stack | Users |
|---|---|---|
| **Web admin panel** (`/`) | Laravel 13, PHP 8.3, MySQL, Bootstrap 5, Sanctum, spatie/permission, mPDF | Super admin, manager, cashier, accountant, field officer |
| **Mobile app** (`flutter_app/`) | Flutter 3, Riverpod, Dio, Hive (offline queue) | Field officers (and staff) collecting in the field |

Both are bilingual (**বাংলা** default, English).

## Features at a glance

- **Members** — onboarding wizard (member + savings + loan in one flow), documents, nominees, statements (PDF)
- **Savings** — daily / weekly / monthly programs, deposits, withdrawals, closing, welfare-fund split, receipts
- **Loans** — products, applications → approval → disbursement, schedules, repayments, overdue tracking, write-off
- **Field collection** — daily/weekly/monthly collection sheets, printable sheets, per-officer settlements
- **Cash & bank** — daily cash register, income/expense with categories, bank accounts, funds
- **Reports** — summary, collection, savings, loans, cash, area & officer performance; PDF/CSV export
- **Audit log** — every edit/delete/reversal is recorded
- **Offline mobile collection** — collections queue on the device and sync automatically (duplicate-safe)

## Quick start (web)

```bash
composer install
cp .env.example .env        # set DB_* for MySQL
php artisan key:generate
php artisan migrate --seed  # roles, permissions, admin user, sample programs
php artisan storage:link
php artisan serve
```

Seeded login accounts are defined in `database/seeders/DatabaseSeeder.php` (and
`DemoDataSeeder.php` for demo staff). Change them before going live.

## Quick start (mobile)

```bash
cd flutter_app
flutter pub get
flutter run
```

The API host is set in `flutter_app/lib/core/api/api_endpoints.dart` (`host`).

## Documentation

| Doc | What's inside |
|---|---|
| [docs/SETUP.md](docs/SETUP.md) | Full install, configuration, deployment, building the APK |
| [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) | Modules, roles, data model, account numbers, offline sync design |
| [docs/API.md](docs/API.md) | Mobile REST API reference |
| [docs/USER_GUIDE.md](docs/USER_GUIDE.md) | Day-to-day workflows for office staff and field officers |
| [docs/REVIEW.md](docs/REVIEW.md) | Code/UX review: known issues and the improvement roadmap |
| [Project Outline](Bangladesh%20Co-operative%20Somiti%20Management%20System%20—%20Project%20Outline.md) | Original functional specification |

## Tests

```bash
php artisan test                 # uses the MySQL database ekota_somiti_test (see phpunit.xml)
cd flutter_app && flutter test
```
