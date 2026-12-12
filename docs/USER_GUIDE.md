# User Guide

> Switch language any time: web → language menu (বাংলা / English) in the top bar; mobile → language button in the app bar.

## Who does what

| Role | Typical daily work |
|---|---|
| **Field officer** | Collect savings & loan installments (mobile), onboard members, create loans, hand cash to office (settlement) |
| **Cashier** | Open/close the cash register, receive settlements, deposits & withdrawals at the counter |
| **Manager / Admin** | Create & disburse loans, manage members, programs, products, areas, users; view reports |
| **Accountant** | Income/expense, bank accounts, funds, financial reports |
| **Super admin** | Everything, plus settings, permissions and the audit log |

---

## Web panel

### Finding things fast
- Press **`/`** anywhere to jump to the member search box. Search by member ID, name, mobile,
  savings or loan account number. Use ↑/↓ and Enter to open a result.
- The floating **+** button opens quick actions (new member, onboarding, savings account, loan application).
- Success messages disappear after a few seconds; error messages stay until you close them.

### Onboard a new member
**Members → New Onboarding**: one form creates the member, an optional savings account and an
optional loan application. Add photo, NID and nominee details, then **Save**.

### Savings
1. **Savings → Accounts → New** to open an account under a program (daily/weekly/monthly).
2. Deposit: **Savings → Deposits → New**, or from the collection sheet.
3. Withdraw: **Savings → Withdrawals → New** (balance is checked).
4. Close: open the account → **Close account** (settles the balance).
5. Every transaction has a printable / PDF receipt.

### Loans
1. **Loans → Applications → New** (officers can also submit from the mobile app).
2. Saving the application **approves and disburses it immediately**. The installment
   schedule is generated automatically, so check the amount, term and product before saving.
3. Repayment: loan page → **Repay**, or via the loan collection sheet.
4. **Loans → Overdue** lists late loans with filters (area, officer, days late).

### Daily collection sheets
**Collection → Savings / Loans** → pick *Daily / Weekly / Monthly* and the date.
Enter amounts per row and save; use **Print** for a paper sheet for officers.

### Settlement (officer cash hand-over)
**Collection → Settlements**: create (or receive one submitted from the mobile app),
verify the cash, click **Receive**. The amount enters the cash register.

### Cash register
**Cash → Register**: open the register in the morning with the opening balance, record
miscellaneous cash in/out, close at day end. Every collection is entered automatically.

### Correcting mistakes
Use **Edit**, **Delete** or **Reverse** on a transaction (permission required). Balances are
recalculated and the change is recorded in **Audit log** with old and new values.
Prefer **Reverse** for money already handed over — it keeps a visible trail.

### Reports
**Reports**: summary, collection, savings, loans, cash, area and officer performance.
Filter by date / area / officer; export as PDF or CSV.

---

## Mobile app (field officers)

### Sign in
Use your registered **mobile number** and password. If your session expires you are sent back to
the login screen. **Collections saved offline are kept** and sync after you sign in again.

### Home (dashboard)
Shows today's target, collected amount, due and member counts. Pull down to refresh.

### Collecting
1. Bottom bar → **Savings** or **Loans** collection; choose *Daily / Weekly / Monthly*; change the
   date with the arrows or the calendar.
2. The amount box is pre-filled with the expected/due amount. Edit it if needed, then tap **Collect**.
3. If you type an amount far above the expected installment (e.g. an extra zero), the app asks
   you to confirm. Tap **Edit amount** to fix it.
4. Paid rows turn green; partial rows show what is still due.
5. Tap a receipt to share it with the member (WhatsApp/SMS).

### Working offline
- No internet? Collect as usual. The app shows an **offline banner** and saves each collection on
  the phone (the pending counter shows how many).
- When the connection returns, the app syncs automatically. You can also open the pending list
  and tap **Sync now**.
- Items are never posted twice, even if the network drops halfway through a sync.
- If an item fails (e.g. the account was closed), it stays in the pending list with the reason.
  Show it to the office before deleting it.

### Members, savings & loans
- **Members**: search, view details, accounts and documents; add a new member or run onboarding.
- **Savings / Loans**: open an account, view balance, schedule and history.
- **Loan application**: submitting it creates and disburses the loan straight away, so double-check before you submit.

### Settlement (end of day)
**Settlement** shows the cash you collected and haven't handed over yet. Submit it, give the cash
to the cashier, and the office marks it as received.
