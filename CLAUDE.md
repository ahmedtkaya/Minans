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

- `lib/main.dart` → `AuthWrapper` (`lib/pages/auth/`) gates on FirebaseAuth state, then `MainPage` hosts the tabbed pages (Dashboard, Reports, Savings, Profile).
- `lib/services/` — all backend access lives here, not in widgets:
  - `firestore_service.dart` — single service for all Firestore CRUD. **All user data is namespaced under `users/{uid}/{collection}`** via the `_col()` helper (collections: `transactions`, `goals`, `assets`, `cards`). Amounts are stored loosely-typed; use its `_parseAmount`-style defensive parsing when reading.
  - `gemini_service.dart` — despite the filename, contains `GroqService`: calls the Groq chat API to generate AI insights from the last 3 months of transactions, persisting results to the `ai_insights` collection. The API key is hardcoded in this file.
  - `market_price_service.dart` — fetches USD/EUR/gold→TRY rates from the free fawazahmed0 currency API (CDN primary, Cloudflare fallback, no key).
  - `auth_service.dart` — FirebaseAuth wrapper.
- `lib/models/` — data models with `toMap`/`fromMap` for Firestore; `lib/models/enums/` holds enums (bank, category, card type, asset type, time filter) whose UI labels/colors/icons live in `lib/extensions/`.
- `lib/widgets/` — widgets are grouped in subfolders named after the page that uses them (e.g. `widgets/dashboard_page/`, `widgets/add_transactions_page/`). New page-specific widgets go in a matching folder.
- Time filtering (today/week/month/year) is a recurring pattern: `TimeFilterType` enum + `_getStartDate` logic in `FirestoreService`.

## Conventions

- UI strings, comments, and error messages are in Turkish — keep new ones consistent.
- Service methods wrap Firestore errors in `throw Exception('… eklenemedi/silinemedi: $e')`-style messages.
- Crashlytics captures fatal Flutter errors (set up in `main.dart`).
