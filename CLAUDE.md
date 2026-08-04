# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

"Minans" — a personal finance Flutter app (Turkish-language UI) backed by Firebase. Tracks transactions, cards, assets (USD/EUR/gold), and savings goals, with AI-generated spending insights. Published to the Play Store; Android is the primary target.

## Commands

```bash
flutter pub get            # install dependencies
flutter run                # run the app (requires a device/emulator)
flutter analyze            # lint (flutter_lints via analysis_options.yaml)
flutter test               # run tests
flutter test test/widget_test.dart   # run a single test file
flutter build appbundle    # Play Store release build
```

## Architecture

Plain Flutter + Firebase, no state-management library — pages use `StatefulWidget` + `StreamBuilder` over Firestore streams. No routing package; navigation is `Navigator.push` and a bottom-navbar index in `lib/pages/main_page.dart`.

- `lib/main.dart` → `AuthWrapper` (`lib/pages/auth/`) gates on FirebaseAuth state, then `MainPage` hosts the tabbed pages (Dashboard, Reports, Savings, Profile). `MaterialApp` is wrapped in a `ValueListenableBuilder<ThemeMode>` bound to `ThemeService.themeMode`, so toggling the theme rebuilds the whole app.
- `lib/services/` — all backend access lives here, not in widgets:
  - `firestore_service.dart` — single service for all Firestore CRUD. **All user data is namespaced under `users/{uid}/{collection}`** via the `_col()` helper (collections: `transactions`, `goals`, `assets`, `cards`, `recurring_payments`). Amounts are stored loosely-typed; use its `_parseAmount`-style defensive parsing when reading.
  - `gemini_service.dart` — despite the filename, contains `GroqService`: calls the Groq chat API to generate AI insights from the last 3 months of transactions, persisting results to the `ai_insights` collection. The API key is hardcoded in this file. **One analysis per user per day**: each insight doc carries a `dateKey`; if today's key already exists it is served from Firestore instead of hitting the API.
  - `market_price_service.dart` — fetches USD/EUR/gold→TRY rates from the free fawazahmed0 currency API (CDN primary, Cloudflare fallback, no key).
  - `net_worth_service.dart` — backend'in `/api/net-worth` uçlarını sarar; net değeri TL/USD/gram altın cinsinden getirir (Alım Gücü Karnesi). Yanıt SharedPreferences'ta `net_worth_report_cache` altında tutulur, aynı gün içinde tekrar istek atılmaz, offline'da oradan okunur. Birim dönüşümü backend'de yapılır — mobilde kur aritmetiği yazma. Kart: `widgets/report_page/purchasing_power_card.dart` (kurulum/backfill/veri/cache/gizli durumları), detay: `pages/purchasing_power_page.dart`.
  - `notification_service.dart` — static `NotificationService` over two channels: **OneSignal** push (app-id hardcoded) for panel-scheduled campaigns, and **flutter_local_notifications** for a conditional "no spend today" reminder at 22:00. `init()` (called once in `main.dart`) boots OneSignal + the timezone DB + the local plugin; `login(uid)`/`logout()` bind the OneSignal subscription to the Firebase uid and are wired into `auth_service.dart`. `MainPage` subscribes to the transaction stream and calls `syncNoSpendReminders` reactively — it (re)schedules or cancels the next 7 days' 22:00 reminders depending on whether each day already has an expense.
  - `theme_service.dart` — static `ThemeService` holding a `ValueNotifier<ThemeMode>` (light/dark), persisted to `shared_preferences` under `theme_mode`. `init()` is called in `main()` before `runApp`; `setDark(bool)` flips + saves the preference and updates the system UI overlay. Toggled from the Profile page.
  - `auth_service.dart` — FirebaseAuth wrapper; also calls `NotificationService.login/logout` on sign-in/out.
- `lib/theme/` — centralized theming. `app_colors.dart` defines `AppColors` (a `ThemeExtension`) with `light`/`dark` variants; `app_theme.dart`'s `AppTheme.light`/`AppTheme.dark` build the `ThemeData` (plus `overlayStyle()`). Prefer these theme colors over hardcoded `Color(...)` in new widgets so dark mode stays consistent.
- `lib/models/` — data models with `toMap`/`fromMap` for Firestore (`transaction`, `card`, `asset`, `goal`, `recurring_payment`, `user`, `ai_insight`); `lib/models/enums/` holds enums (bank, category, card type, asset type, time filter) whose UI labels/colors/icons live in `lib/extensions/`. `bank_extension.dart`'s `logoAsset` getter maps each bank to a PNG in `assets/` (bundled bank logos, declared in `pubspec.yaml`).
- `lib/pages/` — beyond the four tab pages: `add_transaction_page`, `add_card_page`/`cards_page`, `add_asset_page`/`all_assets_page`, `recurring_payments_page` (sabit ödemeler), and `notification_page` (AI insights + expense analysis).
- `lib/widgets/` — widgets are grouped in subfolders named after the page that uses them (e.g. `widgets/dashboard_page/`, `widgets/add_transactions_page/`). New page-specific widgets go in a matching folder.
- Time filtering (today/week/month/year) is a recurring pattern: `TimeFilterType` enum + `_getStartDate` logic in `FirestoreService`.
- Transactions can be paid by a saved card or in cash ("nakit"), selected via `widgets/add_transactions_page/card_selector.dart`; recurring payments (sabit ödemeler) are a separate collection selectable from the add-transaction flow.

## Conventions

- UI strings, comments, and error messages are in Turkish — keep new ones consistent.
- Service methods wrap Firestore errors in `throw Exception('… eklenemedi/silinemedi: $e')`-style messages.
- Support light **and** dark themes: pull colors from `Theme.of(context)` / `AppColors` rather than hardcoding them.
- Kazanç/kayıp renkleri `AppColors.gainColor` / `lossColor` üzerinden alınır (alım gücü kartı vb.).
- Crashlytics captures fatal Flutter errors (set up in `main.dart`).
- Local notifications require Android setup that's easy to miss: `POST_NOTIFICATIONS` + `RECEIVE_BOOT_COMPLETED` permissions and the flutter_local_notifications boot receivers in `AndroidManifest.xml`, plus core-library desugaring in `android/app/build.gradle.kts`.
