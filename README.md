# FitTrack

A Flutter fitness tracking app built with Firebase for CS 4750 at Cal Poly Pomona.

## Features

- Email/password authentication (sign up & sign in)
- Home dashboard with streak tracking and daily summary
- Log workouts in 3 steps: choose category, add exercises, review & save
- Exercise library with search and muscle group filtering
- Exercise detail screen with full instructions and tips
- Progress screen with weekly calorie chart and workout heatmap
- Workout history with session detail view
- Profile screen with edit profile and daily notification reminder

## Firebase Setup

This repository does **not** include Firebase configuration files for security reasons. To build and run the app you must add your own:

1. Create a Firebase project at [console.firebase.google.com](https://console.firebase.google.com)
2. Register an Android app with package name `com.example.fit_track`
3. Download `google-services.json` and place it at `android/app/google-services.json`
4. Install the FlutterFire CLI and run:
   ```
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```
   This generates `lib/firebase_options.dart`
5. Enable **Email/Password** sign-in in Firebase Console → Authentication → Sign-in method
6. Create a **Firestore** database in Firebase Console (Standard mode)

## Getting Started

```bash
flutter pub get
flutter run
```

## Tech Stack

- Flutter (Dart)
- Firebase Auth
- Cloud Firestore
- Firebase Storage
- Firebase Cloud Messaging
- Provider (state management)
- fl_chart (charts)
