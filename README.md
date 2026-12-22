# Hazel

A native iOS (`cupertino_ui`) offline-first scheduling app built with Flutter (English & 繁體中文), unifying:

1. **Personal Daily Planner & Calendar** — Chronological daily timeline with live current-time indicator, interactive 7-day strip, Month grid, Upcoming Agenda filters, recurring events (`none`, `daily`, `weekdays`, `weekly`, `monthly`), dedicated daily **Memos** (`備忘錄`), tasks, and reminder alerts.
2. **General Bookings** — Freely enter any appointment, reservation, or meeting (dentist, restaurant, haircut, class, call) with custom duration and conflict-free open slot suggestions based on your bookable days, hours, buffers, and slot interval.
3. **Recurring Routines** — Recurring daily/weekly blocks with streak tracking, booking-shield toggles, weekly hour metrics, and one-tap daily check-off.

All data is stored privately on-device via `shared_preferences` (JSON snapshot) for instant offline access.

## Running & Testing

### Preview Locally in Browser (Windows / macOS / Linux)

```bash
flutter pub get
flutter run -d chrome
```

### Run Static Analysis & Tests

```bash
flutter analyze
flutter test
```

## Building an iOS `.ipa`

> **Note:** Apple's Xcode & iOS SDK only run on macOS, so `flutter build ipa` cannot execute directly on Windows.

### Option 1: Build `.ipa` Automatically on GitHub Actions (No Mac Required)

This repository includes [build-ios-ipa.yml](.github/workflows/build-ios-ipa.yml) running on `macos-latest`:

1. Commit and push your changes to `main` (or trigger **Build iOS IPA** manually under the GitHub repository's **Actions** tab).
2. Download the `Hazel-unsigned-ipa` artifact (`Hazel-unsigned.ipa`) from the finished workflow run.
3. Sideload onto your iPhone with **AltStore** or **Sideloadly**, or sign with your Apple Developer certificate.

### Option 2: Build Signed `.ipa` Locally on macOS + Xcode

```bash
flutter pub get
flutter build ipa --release
```

Open `ios/Runner.xcworkspace` in Xcode to configure your Signing Team and Bundle Identifier (`com.hazel.hazel`) for TestFlight or App Store distribution.
