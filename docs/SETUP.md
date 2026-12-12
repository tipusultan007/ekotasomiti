# Setup & Deployment

## 1. Requirements

| Component | Version |
|---|---|
| PHP | 8.3+ with `mbstring`, `gd`, `zip`, `intl`, `pdo_mysql` |
| MySQL / MariaDB | 8.0+ / 10.6+ |
| Composer | 2.x |
| Node (optional) | 20+ — only if you change Vite assets |
| Flutter | SDK matching `flutter_app/pubspec.yaml` (`sdk: ^3.12`) |

## 2. Web application

```bash
composer install
cp .env.example .env
php artisan key:generate
```

Edit `.env`:

```dotenv
APP_NAME="Ekota Somiti"
APP_URL=https://your-domain.example
APP_ENV=production
APP_DEBUG=false          # must be false in production
APP_LOCALE=bn            # default UI language (bn | en)

DB_CONNECTION=mysql
DB_DATABASE=ekota_somiti
DB_USERNAME=...
DB_PASSWORD=...

SESSION_DRIVER=database
CACHE_STORE=database     # also used for offline-sync locks
QUEUE_CONNECTION=database
```

Then:

```bash
php artisan migrate --seed
php artisan storage:link        # member photos/documents are served from public/storage
php artisan optimize            # production only: caches config/routes/views
```

> On shared hosting without SSH, a **super admin** can open `/storage-link` once while logged in
> to create the storage symlink.

### Scheduler / queue (production)

```cron
* * * * * cd /path/to/app && php artisan schedule:run >> /dev/null 2>&1
```

Run a queue worker (Supervisor / systemd) if you move PDF generation or notifications to jobs:
`php artisan queue:work --tries=3`.

### Local development on WAMP

1. Put the project under `D:\wamp_projects\ekota-somiti`, create a virtual host pointing to `public/`.
2. Create databases `ekota_somiti` and `ekota_somiti_test`.
3. `php artisan migrate --seed`, then browse to the virtual host.

## 3. Mobile app

```bash
cd flutter_app
flutter pub get
flutter gen-l10n          # regenerates lib/l10n (also done automatically by `flutter run`)
flutter run               # device / emulator
```

### Point the app at your server

`lib/core/api/api_endpoints.dart`:

```dart
static const String host = 'https://your-domain.example';
```

For a local server from an Android emulator use `http://10.0.2.2:8000`; from a real
device use your PC's LAN IP. (Android blocks plain `http` unless cleartext is allowed —
use HTTPS for production.)

### Build a release APK

```bash
flutter build apk --release        # build/app/outputs/flutter-apk/app-release.apk
flutter build appbundle --release  # for Play Store
```

Configure signing in `android/key.properties` before publishing.

## 4. Tests

```bash
php artisan test                         # Laravel feature tests (MySQL test DB from phpunit.xml)
php artisan test --filter=CollectionSync # a single test class
cd flutter_app && flutter analyze && flutter test
```

## 5. Production checklist

- [ ] `APP_DEBUG=false`, `APP_ENV=production`, HTTPS enforced
- [ ] Seeded default passwords changed; unused demo users removed
- [ ] `php artisan optimize` after every deploy
- [ ] Daily database backup (e.g. `mysqldump` + off-site copy)
- [ ] `storage/` and `bootstrap/cache/` writable by the web server
- [ ] Mobile app `host` points at production
