# MyTravaly Test App

A small, focused Flutter app that demonstrates:
- Google Sign-In UI (frontend-only)
- A Home screen with sample hotels and a search form
- Search results with API integration and scroll pagination

## What’s inside

- Pages
  - Login: Google Sign-In button and simple UX to continue into the app (no backend call).
  - Home: Search bar with autocomplete, date/guests/rooms pickers, and a small sample list.
  - Search Results: Results list driven by the search APIs, with incremental loading on scroll and friendly error states.

- Tech/Packages
  - State management: `flutter_bloc` (cubits for auth and hotels)
  - Codegen: `freezed_annotation` (with `build_runner`), `json_annotation`
  - HTTP: `dio`
  - Routing: `go_router`
  - DI: `get_it`
  - Persistence: `shared_preferences` (stores a one-time device token)
  - Utilities: `intl` for dates
  - Auth UI: `google_sign_in` (frontend-only usage)

- Structure (condensed)
  - `lib/core`: API client, error handling, constants, device-service (device token)
  - `lib/features/auth`: mock Google Sign-In flow with cubit
  - `lib/features/hotels`: clean-ish split into data/domain/presentation
    - data: remote data source and simple models
    - domain: entities and repository interface
    - presentation: cubits and pages (with `pages/widgets` for small UI parts)

## Project requirements (how they’re met)

- Google Sign-In UI: Implemented in the Login page, frontend-only.
- Home page: Sample hotels, destination search with autocomplete, and a clear CTA to search.
- Search Results: Uses the provided APIs (autocomplete + results), with scroll-based pagination and in-view loader.
- Error handling: Server/network errors surface as human-readable messages in the view.

## Running the app

1. Flutter 3.9+ is recommended (pubspec SDK: ^3.9.2)
2. Install dependencies:
   - `flutter pub get`
3. Run on a device/emulator:
   - `flutter run`

No extra setup is required; device registration is handled automatically and cached.

## Notes on code style

The app uses a light clean-architecture approach. Cubits hold functional logic; pages focus on UI. Small UI pieces are extracted to keep pages readable.

