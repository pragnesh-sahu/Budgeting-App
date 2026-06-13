# Budget Buddy

An offline-first personal budgeting app built with Flutter. All data is stored
locally on the device in SQLite — nothing is uploaded anywhere.

This is an original codebase. It implements common budgeting **functionality**
(category/envelope budgets, recurring bills, savings goals, reports, multi-account,
multi-currency). It is not a copy of any specific commercial app and ships with
its own design, code, and naming.

## Features

- **Accounts** — multiple accounts, each with its own currency and opening balance; live balances.
- **Transactions** — income, expense, and transfers between accounts; notes, dates, swipe-to-delete.
- **Category / envelope budgets** — set a monthly limit per category and watch live progress; over-budget warnings.
- **Recurring bills & subscriptions** — daily/weekly/monthly/yearly rules that auto-generate transactions when due.
- **Savings goals** — targets with progress bars, deadlines, add/withdraw contributions.
- **Reports** — pie chart of monthly category spending and a 6-month income-vs-spending bar chart.
- **Multi-currency** — per-account currencies plus a base currency; manual exchange rates for net-worth totals (fully offline).
- **Light / dark / system** theme.

## Requirements

- Flutter **3.24 or newer** (Dart 3.3+). Run `flutter --version` to check; `flutter upgrade` if needed.
- For an Android APK: Android SDK + a connected device or emulator (installed automatically with Android Studio).

## Build & run

```bash
# 1. Unzip, then from inside the project folder:
cd budget_app

# 2. Generate the platform folders (android/, ios/) for this project.
#    Keeps your lib/ and pubspec.yaml; just adds the native scaffolding.
flutter create .

# 3. Fetch dependencies
flutter pub get

# 4. Run on a connected device/emulator
flutter run

# 5. Build a release APK
flutter build apk --release
# Output: build/app/outputs/flutter-apk/app-release.apk
```

Copy that `app-release.apk` to your phone and install it (you may need to allow
"install from unknown sources").

## Project layout

```
lib/
  main.dart                  app entry, theme + provider wiring
  theme/app_theme.dart       Material 3 light/dark theme
  models/models.dart         Account, Category, Transaction, Budget, Recurring, Goal
  data/app_database.dart     SQLite schema + CRUD
  services/currency_service.dart  formatting + manual FX conversion
  state/app_state.dart       ChangeNotifier: all data + business logic
  widgets/common.dart        small shared widgets
  screens/                   dashboard, transactions, add/edit, budgets,
                             recurring, goals, reports, accounts, settings, shell
```

## Notes

- First launch seeds two sample accounts (Cash, Bank) and a starter set of
  categories. Edit or delete them from **More → Accounts** and **Settings → Categories**.
- Exchange rates are entered manually under **Settings → Exchange rates** (a rate is
  "1 unit of X = N base-currency units"). Unknown rates default to 1.0.
- To wipe all data, uninstall the app or clear its storage in Android settings.

## Ideas to extend

- CSV import/export and an encrypted local backup file.
- Notifications a few days before a recurring bill is due.
- Budget periods other than monthly; rollover of unspent budget.
- Custom category icons (an icon picker).
```
