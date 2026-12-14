# PRAiGO – Join a Hangout

A local-first Flutter application for college students to discover, create, and join spontaneous campus hangouts happening in the next few hours (chai breaks, pickup football, study jams, and casual meetups).

## Features

- **Upcoming Hangout Feed**:
  - Displays hangouts within a configurable upcoming window (`Next 3h`, `Next 6h`, `Next 12h`, `Next 24h`, defaulting to `6h`).
  - Sorted chronologically by start time, earliest first.
  - Distinct visual treatments for **Available**, **Joined**, and **Full** hangouts.
  - Real-time participant progress bar, remaining spots counter, and disabled join state when full.
  - Responsive single-column list on phones and 2-column grid on wider screens (`LayoutBuilder`).
  - Pull-to-refresh, loading state, error retry state, and empty state with quick actions.
- **Create Hangout Flow**:
  - Modal bottom sheet with quick time offsets (`+20 min`, `+45 min`, `+1 hr`, `+2 hrs`) and full date/time pickers.
  - Inline validation for required title, required location, future start time, and positive participant capacity.
  - Automatically includes the creator as the first participant (`currentParticipants == 1`).
  - Updates the feed immediately and displays confirmation feedback.
- **Join & Leave Business Logic**:
  - Prevents joining full hangouts or joining the same hangout twice.
  - Leaving frees up one spot immediately without ever dropping below zero or exceeding capacity.
  - Persisted mock local user identity (`UserIdentity`) and hangout state via `SharedPreferences`.

## Technology Stack

- **Flutter** `3.35.5` / **Dart** `3.9.2` (Material 3)
- **flutter_riverpod** (`^3.3.2`) — `AsyncNotifier` & `Notifier` state management + dependency injection
- **shared_preferences** (`^2.5.5`) — lightweight local persistence
- **intl** (`^0.20.3`) — date and time formatting

## Architecture Overview

The app follows a clean, feature-oriented layered architecture:

- **Presentation (`presentation/`)**: Stateless/Consumer widgets (`HangoutFeedScreen`, `HangoutCard`, `CreateHangoutSheet`, `EmptyHangoutsView`, `HangoutStatusBadge`) that render state and delegate actions without embedding business rules.
- **Application (`application/`)**: Riverpod providers and `HangoutFeedNotifier` (`AsyncNotifier`) acting as the single source of truth for feed state and mutations.
- **Domain (`domain/`)**: Immutable entities (`Hangout`, `UserIdentity`), repository contract (`HangoutRepository`), and pure stateless business rules (`HangoutRules`).
- **Data (`data/`)**: `HangoutLocalDataSource` (`SharedPreferences` JSON storage + first-launch sample seeding) and `LocalHangoutRepository`.

## Folder Structure

```text
lib/
├── main.dart
├── app/
│   ├── app.dart
│   └── theme/
│       └── app_theme.dart
├── core/
│   ├── constants/
│   │   └── hangout_constants.dart
│   ├── errors/
│   │   └── hangout_exception.dart
│   └── utils/
│       └── date_time_formatter.dart
└── features/
    └── hangouts/
        ├── application/
        │   └── hangout_providers.dart
        ├── data/
        │   ├── datasources/
        │   │   ├── hangout_local_datasource.dart
        │   │   └── sample_hangouts.dart
        │   └── repositories/
        │       └── local_hangout_repository.dart
        ├── domain/
        │   ├── models/
        │   │   ├── hangout.dart
        │   │   └── user_identity.dart
        │   ├── repositories/
        │   │   └── hangout_repository.dart
        │   └── services/
        │       └── hangout_rules.dart
        └── presentation/
            ├── screens/
            │   └── hangout_feed_screen.dart
            └── widgets/
                ├── create_hangout_sheet.dart
                ├── empty_hangouts_view.dart
                ├── hangout_card.dart
                └── hangout_status_badge.dart

test/
└── features/
    └── hangouts/
        ├── application/
        │   └── hangout_feed_notifier_test.dart
        ├── data/
        │   └── local_hangout_repository_test.dart
        └── domain/
            └── hangout_rules_test.dart
```

## Prerequisites

- Flutter SDK (`>= 3.35.0`, Dart `^3.9.2`)
- Android Studio / Xcode (for running on Android or iOS simulators/devices)

## Installation & Running

```bash
# 1. Install dependencies
flutter pub get

# 2. Run the app on a connected device or simulator
flutter run
```

## Running Tests & Static Checks

```bash
# Format check
dart format --output=none --set-exit-if-changed lib test

# Static analysis
flutter analyze

# Automated unit, repository, and state tests
flutter test
```

---

## Product Note

### 1. Who is this first screen for, and what did you deliberately leave out?
This first screen is built for **spontaneous campus students between classes or in hostels**—people who have 30–90 free minutes right now and want a low-friction way to see *what is happening soon, where it is, and whether there is still room* without digging through noisy WhatsApp/Discord group chats.

To keep discovery and joining under 10 seconds, I deliberately left out:
- **Group chat / comments**: Chat adds moderation overhead and slows down the decision to show up; a clear title, exact spot, and start time are enough for v1.
- **Profiles, friends lists, and social feeds**: Early campus liquidity comes from open, activity-first plans rather than curated social graphs.
- **Maps, filters by category, and recurring events**: PRAiGO's core wedge is *spontaneous, near-term* plans; a simple time-window selector beats complex search filters when there are 5–20 active hangouts on campus.

### 2. What is one number you would watch during the first week after launch, and why?
I would watch the **percentage of created hangouts that receive at least one additional participant before their start time** (i.e., `finalParticipants >= 2`).

In a two-sided campus marketplace, raw app opens or total hangouts created can be vanity metrics. If students post hangouts and nobody joins them, creators stop posting within 48 hours and the feed dies. Tracking the "non-zero join rate" directly measures whether the feed creates real-world liquidity and gives creators a fast reward loop—telling us both whether supply matches demand and whether our time window/notifications are surfaced early enough before start time.

### 3. What is the biggest product risk, and what one change would reduce that risk?
The biggest product risk is **ghost hangouts and no-shows**—a student walks across campus to the canteen or turf only to find the creator never showed up or the plan silently fell apart. One bad experience destroys trust in spontaneous meetups.

**One high-leverage change to reduce it**: Add a **15-minute pre-start "Still on?" check-in nudge** for the creator (and joined participants). If the creator taps *"On my way"*, the card displays a live *"Confirmed by host"* badge; if the creator doesn't confirm or cancels, joined students are notified immediately before they leave their dorm or library.

---

## Known Limitations & Future Improvements

- **Local-only persistence**: Hangouts and user identity are stored locally via `SharedPreferences` rather than synced across devices via a backend (e.g., Supabase or Firebase).
- **Single mock user**: A single local `UserIdentity` is used; multi-user authentication and campus `.edu` verification would be added in production.
- **No push notifications**: Reminders before a hangout starts and host confirmation nudges are not yet implemented.
- **Sample data timestamps**: Initial sample hangouts are anchored to the first-launch timestamp; if left untouched for >24 hours, they age out of the upcoming window as expected.
