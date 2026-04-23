# Event-Management-app

Event-Management-app is a Flutter application for browsing, posting, and managing events.

## Features

- User authentication and onboarding flow
- Browse active and expired events
- View event details and external registration links
- Create, edit, and delete your own events
- Profile section with posted events management

## Tech Stack

- Flutter (Dart)
- Firebase (Auth + Firestore)
- Cloudinary (event poster uploads)

## Getting Started

### Prerequisites

- Flutter SDK installed and added to PATH
- Android Studio (or any emulator/device setup)

### Install Dependencies

```bash
flutter pub get
```

### Run the App

```bash
flutter run
```

### Build Release APK

```bash
flutter build apk --release
```

## Project Structure

- `lib/main.dart` - app entrypoint
- `lib/routes/routes.dart` - app routing
- `lib/features/` - feature modules and UI
- `lib/util/` - shared utilities and styles

## Notes

- Firebase and Cloudinary are already configured in this project.
- If you clone this repository fresh, run `flutter pub get` before starting.
