# GiftMind

Local-first birthdays, gift ideas, occasion reminders, and gift budget planner built with Flutter & Material 3.

## Features

- **Local-Only Storage:** Starts completely empty with zero demo data. All people, gift ideas, occasions, budgets, and preferences live in local SQLite (`sqflite`).
- **People Directory:** Track birthdays, relationships (`Family`, `Friend`, `Partner`, `Colleague`, `Other`, or custom labels), notes, and planned budgets. Search by name and filter by relationship.
- **Gift Ideas & Status Flow:** Plan gift ideas per person (and optionally per occasion) with estimated price, store/link, notes, and `Idea` -> `Bought` -> `Given` tracking (recording the date given).
- **Recurring Occasions & Reminders:** Birthdays automatically appear as yearly recurring occasions alongside anniversaries and custom events (with Feb 29 -> Feb 28 non-leap-year fallback). Schedule local reminders via `flutter_local_notifications` + `timezone` with configurable lead times (`On the day`, `1 day`, `3 days`, `1 week`, `2 weeks before`).
- **Upcoming & Calendar:** Next 7 days and next 30 days views sorted soonest first with countdowns and turning ages, occasion-type filters, and a monthly calendar view.
- **Budgets & Stats:** Planned vs actual spent (`Bought` + `Given`) per person and per occasion with over-budget warnings, plus total gifts given, total spent, people tracked, upcoming 30-day count, average priced gift, and monthly gift breakdown.
- **Settings:** Reminder on/off toggle, lead time selector, currency symbol selector, and full local data wipe with confirmation dialog.

## Tech Stack

- Flutter (Material 3)
- `sqflite` / `sqflite_common_ffi`
- `flutter_local_notifications` & `timezone`
- `intl`

## Verification

```bash
flutter pub get
flutter analyze
flutter test
JAVA_TOOL_OPTIONS="-Djava.net.preferIPv4Stack=true" flutter build apk --release
```
