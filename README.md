# Total-X User Management App

A Flutter-based user management application developed for the Total-X Flutter Developer machine test.

## Features

- Firebase Google Sign-In
- Add users with name, phone number, age and profile image
- Search users by name or phone number
- Filter users by age category
- Lazy loading with Firestore pagination
- Image selection from device gallery
- Input validation and error handling
- Logout functionality
- UI based on the provided Figma design

## Technology Stack

- Flutter
- Dart
- Firebase Authentication
- Cloud Firestore
- Provider
- MVVM Architecture
- Image Picker
- Flutter SVG

## Project Structure

```text
lib/
├── models/
├── views/
├── viewmodels/
├── services/
├── widgets/
├── firebase_options.dart
└── main.dart
```

## Architecture

The application follows the MVVM architecture to separate user interface, business logic and data operations. Provider is used for state management.

## Lazy Loading

User records are retrieved from Cloud Firestore in batches of 10 using document-based pagination. Additional records are loaded when the user scrolls near the bottom of the list.

Search and age filtering currently operate on the complete user collection.

## Age Filtering

- All users
- Below 25 years
- Above 25 years

The age threshold follows the provided Figma design and is configurable in the UserViewModel. Users aged exactly 25 appear under All.

## Data Storage

User details are stored in Cloud Firestore under the authenticated account. Profile images are compressed and stored as Base64 strings.

## Getting Started

1. Clone the repository.
2. Install the Flutter SDK.
3. Run `flutter pub get`.
4. Configure Firebase if using a different Firebase project.
5. Run `flutter run`.

## Build APK

```bash
flutter build apk --release
```

## Developer

Zeenath KP

Developed as part of the Total-X Flutter Developer machine test.