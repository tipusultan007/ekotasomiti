# Mobile REST API

Base URL: `{APP_URL}/api` · JSON only · Auth: `Authorization: Bearer <token>` (Laravel Sanctum).

All endpoints except login require a valid token **and** a user allowed to use the mobile app
(field officer or staff). Field officers are limited to their assigned areas.

## Errors

| Status | Meaning | App behaviour |
|---|---|---|
| 401 | Token missing/expired/revoked | Auto-logout → login screen (offline queue kept) |
| 403 | Role not allowed / record outside officer's area | Show message |
| 422 | Validation failed — `{ message, errors: { field: [..] } }` | Show field errors |
| 429 | Too many login attempts (5/min) | Ask to wait |

## Auth

| Method | Path | Body / notes |
|---|---|---|
| POST | `/auth/login` | `phone`, `password` → `{ token, user }` (throttled 5/min) |
| POST | `/auth/logout` | revokes current token |
| GET | `/auth/me` | current user, roles, areas |
| PUT | `/auth/profile` | name, phone, email |
| PUT | `/auth/password` | `current_password`, `password`, `password_confirmation` |

## Dashboard & lookup

| Method | Path | Notes |
|---|---|---|
| GET | `/dashboard` | today's targets, collected, due, counts |
| GET | `/areas` | areas visible to the user |

## Account numbers

Members have no number of their own. Savings accounts and loans carry `account_no`: the number
of the member account (passbook) they belong to, unique per area and shared by several products.
Member payloads have `account_numbers` (e.g. `"00001, 00004"`). Loans still return `loan_no`, an
internal reference; show `account_no` to users.

When a create request opens a **new** account (no `account_id`; onboarding, savings, loan
application), pre-fill the number from `GET /accounts/check-number?area_id=` (`data.next_no`) and
send it back as both `new_account_no` and `suggested_account_no`. If the user types a different
number (a paper passbook), check it live with `GET /accounts/check-number?area_id=&no=`
(`data.available`); the server rejects a used number with a 422 on `new_account_no`. An untouched
suggestion always gets the next free number, even if someone took the suggested one meanwhile.

## Members

| Method | Path | Notes |
|---|---|---|
| GET | `/members` | paginated; `search`, `area_id`, `status` |
| GET | `/members/search?q=` | quick search (name, mobile, NID, account no) |
| GET | `/accounts/check-number?area_id=&no=` | `next_no` for the area; `available` when `no` is given |
| GET | `/members/{id}/accounts` | the member's active accounts for the account picker: `accounts[]` (`id`, `account_no`, `area`, `products`, `has_active_loan`) and `next_no` |
| POST | `/members` | create member |
| GET/PUT | `/members/{id}` | show / update |
| POST | `/members/{id}/photo` | multipart `photo` |
| GET/POST | `/members/{id}/documents` | list / upload (multipart) |
| DELETE | `/members/{id}/documents/{doc}` | |
| POST | `/onboarding` | member + a new account + savings account + optional loan in one call; returns `account.account_no` |

## Savings

| Method | Path | Notes |
|---|---|---|
| GET | `/savings/programs` | active programs |
| GET/POST | `/savings/accounts` | list (filters) / open account; optional `account_id` (empty = new account) |
| GET | `/savings/accounts/member-details/{member}` | existing accounts for a member |
| GET | `/savings/accounts/{id}` | account + recent transactions |
| GET | `/savings/transactions` | transaction history |

## Loans

| Method | Path | Notes |
|---|---|---|
| GET | `/loans` | list (filters) |
| GET | `/loans/products` | active loan products |
| GET | `/loans/applications/member-details/{member}` | member's loans/eligibility |
| GET | `/loans/{id}` · `/loans/{id}/schedule` | loan detail · installment schedule |
| POST | `/loans/applications` | creates the application and disburses the loan immediately (no approval step, by design); optional `account_id` (empty = new account; 422 if the account already has an active loan) |

## Collection

| Method | Path | Notes |
|---|---|---|
| GET | `/collection/savings/{daily\|weekly\|monthly}?date=` | savings collection sheet |
| GET | `/collection/loans/{daily\|weekly\|monthly}?date=` | loan collection sheet |
| POST | `/collection/savings/deposit` | `local_id, account_id, amount, txn_date, payment_method, notes` — returns `duplicate: true` if `local_id` was already posted |
| POST | `/collection/loans/repay` | `local_id, loan_id, amount, collection_date, payment_method, notes` — same `local_id` rule |
| POST | `/collection/sync` | offline batch — see below |

### `POST /collection/sync`

```json
{
  "collections": [
    { "local_id": "k3j9-lq2x-8f…", "type": "savings", "account_id": 12, "amount": 100,
      "txn_date": "2026-12-12", "payment_method": "cash", "notes": "..." },
    { "local_id": "k3j9-lq2y-1a…", "type": "loan", "loan_id": 7, "amount": 550,
      "collection_date": "2026-12-12" }
  ]
}
```

Response:

```json
{
  "message": "Batch sync completed: 2 succeeded, 0 failed.",
  "synced_count": 2, "failed_count": 0,
  "results": [
    { "local_id": "k3j9-lq2x-8f…", "status": "success", "id": 991, "txn_no": "…" },
    { "local_id": "k3j9-lq2y-1a…", "status": "success", "duplicate": true, "id": 512, "txn_no": "…" }
  ]
}
```

**Idempotency:** `local_id` is stored as the transaction `reference` (`offline:<local_id>`).
The direct deposit/repay endpoints and the batch share this check, so a collection first tried
online (timed out) and later sent through the offline batch with the same `local_id` is posted once.
Re-sending the same `local_id` returns the original transaction with `"duplicate": true`
instead of creating a new one. Always send a unique `local_id` per collection.

## Settlements, receipts, reports

| Method | Path | Notes |
|---|---|---|
| GET | `/settlements` · `/settlements/{id}` | officer's settlements |
| GET | `/settlements/preview` | cash in hand to hand over |
| POST | `/settlements` | submit hand-over (office "receives" it on web) |
| GET | `/receipts/{savings\|loan}/{id}` | receipt data for printing/sharing |
| GET | `/reports/collections` | officer's collection history (date range) |
