# Smart Refrigerator Manager — Flutter App

Flutter mobile client for the [Smart Refrigerator Manager backend](https://github.com/sabindaryal/smart-refrigerator-manager-02). It uses Provider for dependency injection and MVVM-style feature view models, and communicates with the Spring Boot API over HTTP/HTTPS.

## Features

- Sign in, create an account, request a password reset code, and set a new password.
- View and manage food inventory, including expiry date, category, quantity, and measurement unit.
- Record partial consumption or food waste by quantity; view waste history.
- Get meal suggestions based on available inventory. Suggestions and allergy matching are not a guarantee that a meal is safe for someone with an allergy.
- View your account profile and save your preferred language as English or Japanese.
- Keep the authenticated session between launches using a persistent session cookie.

QR/barcode scanning is not implemented in this version.

## Architecture

```text
lib/
├── core/
│   ├── l10n/                 # Language helper
│   └── network/              # Dio API client and persistent cookie handling
├── features/
│   ├── auth/                 # Account and session models, repository, view model
│   ├── inventory/            # Food models, repository, view model
│   ├── menu/                 # Meal suggestion repository and view model
│   ├── profile/              # Profile view model
│   └── waste/                # Waste history repository and view model
├── ui/                       # Screens and widgets
└── main.dart                 # Provider setup and app entry point
```

Feature view models use `ChangeNotifier`; repositories call the shared Dio client. The backend remains the source of truth for accounts, inventory, waste history, and menu suggestions.

## Requirements

- Flutter SDK with Dart SDK `^3.11.4` (see `pubspec.yaml`).
- A running Smart Refrigerator Manager Spring Boot backend reachable from the simulator/device.

## Run locally

Start the backend first. From this repository's root:

```sh
flutter pub get
flutter run
```

The default API URL is `http://10.0.2.2:8080` on an Android emulator and `http://127.0.0.1:8080` on iOS simulator/desktop. Override it when needed:

```sh
# Android emulator
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080

# iOS simulator
flutter run --dart-define=API_BASE_URL=http://127.0.0.1:8080

# Physical device: use the backend host's LAN address
flutter run --dart-define=API_BASE_URL=http://192.168.1.10:8080
```

Replace the physical-device example address with the reachable address of your backend. The Android debug manifest permits cleartext HTTP for local development; the release manifest does not enable that override. Use HTTPS for deployed/release environments.

## Configuration and session behavior

`API_BASE_URL` is a Dart compile-time environment value read by `lib/core/network/api_client.dart`. If it is not provided, the app selects the local emulator/simulator default. The app stores the backend session cookie in its application documents directory so it can restore the session after relaunch.

## Main dependencies

- `provider` — dependency injection and `ChangeNotifier` view models.
- `dio` — HTTP client.
- `cookie_jar` and `dio_cookie_manager` — persistent session cookie management.
- `path_provider` — application documents directory for the cookie store.
