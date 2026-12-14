# WalletWave

## Project Overview

WalletWave is a personal finance application built with Flutter and Dart. It helps users manage their income, expenses and daily transactions in one place.

## Features

- Financial dashboard
- Total balance calculation
- Income and expense tracking
- Add new transactions
- Transaction category filtering
- Recent transaction history
- Local data storage
- Responsive user interface
- Custom application logo

## Technologies Used

- Flutter
- Dart
- SharedPreferencesAsync
- Material UI
- Intl

## Project Structure

lib/
  data/
  models/
  screens/
  widgets/
  main.dart

## Getting Started

Install the project dependencies:

```bash
flutter pub get
```

Run the application:

```bash
flutter run -d chrome
```

## Testing

Check the code for issues:

```bash
flutter analyze
```

Run automated tests:

```bash
flutter test
```

## Production Build

```bash
flutter build web --release
```

## Development Status

- Flutter analysis: No issues found.
- Automated widget test: Passed.
- Web release build: Successful.


## Application Screenshots

![WalletWave Screenshot ](assets/screenshots/screenshot.png)

![WalletWave Screenshot 1](assets/screenshots/screenshot1.png)

![WalletWave Screenshot 2](assets/screenshots/screenshot2.png)

## Developer

George Addai

Information Technology Student and Flutter Developer.

## Week 2 – Transaction Management

During Week 2 of my SkillMe Flutter App Development Internship, I upgraded WalletWave with improved transaction management and a redesigned financial dashboard.

### Features
- Add, edit and delete income and expense transactions.
- Automatic balance calculations.
- Transaction form validation.
- Category selection and date picker.
- Swipe-to-delete with Undo functionality.
- Live transaction search and filtering.
- Cash flow visualization.
- Responsive dashboard with light and dark modes.
- Local transaction storage.

### Technologies
- Flutter
- Dart
- SharedPreferences
- Git and GitHub

### Testing
- Flutter static analysis: Passed.
- Flutter widget tests: Passed.

### Demonstration
A screen recording demonstrating the Week 2 features is included in the project.

Developed as part of my SkillMe App Development Internship.

## Week 3 – Local Database & Monthly View

Hive stores transaction records locally. Existing Week 2 saved records are migrated once from SharedPreferences. New installations start empty. Each transaction has a stable ID; the repository provides getAll, add, update, delete and clear. The dashboard filters by month and year, and includes loading, retry, empty and save-error states. Settings offers confirmed deletion of all records.

Week 3 verification pending: run `flutter pub get`, `flutter analyze`, `flutter test`, and fully stop/restart the app using the same browser origin to verify persistence. Test add/edit/delete, Undo, month boundaries, empty months and clear-data confirmation. Earlier test results above apply only to earlier versions.

## Week 4 — Budgets, insights and release

TransactionProvider (ChangeNotifier) owns transaction state and uses the existing Hive repository. The selected month controls totals, category pie chart and CSV export. A recurring monthly spending limit is saved using SharedPreferencesAsync; spending above 80% displays a warning. Light/dark themes and INR formatting are retained.

### Run and test

- `flutter pub get`
- `flutter analyze`
- `flutter test`
- `flutter run -d web-server --web-port=8080` (open normal Chrome at localhost:8080)
- Set a budget of ₹2,000, add expenses totaling ₹1,700, check the red warning and category totals, restart and verify persistence. Check other months, edit/delete, dark mode and CSV export.
- `flutter build apk --release` or `flutter build web --release`. Test the output and attach the APK or zipped web build to a GitHub release.

### Screenshots and demo

Add actual Week 4 screenshots of dashboard, insights and budget warning here after testing. Record a 60-second demonstration. No release binary is included in this source update.
