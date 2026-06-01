# Vietnam Travel Guide

Flutter app for a Vietnam travel guide project with User, Staff, and Admin UI flows.

## Tech Stack

- Flutter / Dart
- Firebase Core
- Firebase Authentication
- Cloud Firestore
- Firebase Storage
- Android configured with FlutterFire

Firebase project:

```text
travel-app-nhom7
```

## Current Status

- UI screens for User, Staff, and Admin are available.
- App still uses mock data in `lib/data/`.
- Firebase config is generated for Android.
- Real Firebase Auth, Firestore queries, Storage upload, reviews, itinerary, and favorites sync are not fully implemented yet.

## Project Setup

Install dependencies:

```bash
flutter pub get
```

Check connected devices:

```bash
flutter devices
```

Run on Android device or emulator:

```bash
flutter run -d <device_id>
```

Build debug APK:

```bash
flutter build apk --debug
```

Run analyzer:

```bash
flutter analyze
```

## Firebase Setup

Firebase was configured with FlutterFire CLI:

```bash
flutterfire configure --project=travel-app-nhom7 --platforms=android
```

Generated/used files:

- `lib/firebase_options.dart`
- `android/app/google-services.json`
- `firebase.json`

On Windows, if `flutterfire` is not recognized, add this folder to PATH and open a new terminal:

```text
C:\Users\Admin\AppData\Local\Pub\Cache\bin
```

If PowerShell blocks `firebase.ps1`, use:

```bash
firebase.cmd <command>
```

## Important Notes For Developers

- Do not commit build outputs from `build/`.
- Do not commit release signing files such as keystores or `key.properties`.
- Do not remove `firebase_storage` unless the team decides to remove Storage support.
- The current Firebase config is Android-only. Do not run Web/Windows unless those platforms are configured with FlutterFire.
- Login currently still uses mock role routing in the UI and must be replaced with Firebase Auth plus Firestore role lookup in a later task.

## Main Folders

```text
lib/constants    App colors, routes, assets, text styles
lib/models       App data models
lib/data         Mock data
lib/widgets      Shared UI widgets
lib/screens      Auth, User, Staff, Admin screens
```

