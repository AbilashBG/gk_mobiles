# GK Mobile Shop

An offline-first Flutter ledger for recording a small shop's sales and expenses.
Financial records are stored locally in SQLite; the selected language is stored
in SharedPreferences.

## Current features

- Dashboard summaries for today, the current week, and the current month.
- Product sales, service income, and expense entry create/edit/delete.
- Partial payments, outstanding service balances, and payment methods.
- Integer-paise calculations for sales, cost of goods, service profit, expenses,
  net profit/loss, and date-range summaries.
- English and Tamil interface selection.

Product purchase cost is recorded on the sale and used only to calculate gross
profit. It must not also be recorded as an operating expense.

## Run

Use Flutter on Android or iOS:

```sh
flutter pub get
flutter run
```

## Verify

```sh
flutter analyze
flutter test
```

Inventory management, customer service job tracking, calendar/report exports,
voice input, and database backup/restore are not implemented yet.
