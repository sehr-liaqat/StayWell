# StayWell

**Care that reminds you.**

StayWell is a Medicine Reminder app built with Flutter and Dart. It was made as the Mobile Application Development mini semester project (BSIT, 7th semester, MNSUAM, Multan).

## Features
- Welcome screen on first launch (name is stored only on the phone)
- Today screen with a greeting, daily progress card, and Missed / Upcoming / Completed medicine cards
- Add / Edit / Delete medicine in a bottom sheet (name, dose, time, repeat days, optional note)
- Local reminder notifications on the chosen days and time
- A dose counts as Missed if it is not marked Taken within 60 minutes of its time
- History screen with a 7-day strip, weekly summary and Taken / Missed list
- Animated splash screen
- All data is stored locally on the phone (no login, no internet needed)

## Tech stack
- Flutter / Dart
- State management: Provider
- Local storage: shared_preferences
- Notifications: flutter_local_notifications + timezone (Asia/Karachi)
- Font: Poppins (google_fonts), date formatting: intl

## Project structure
```
lib/
  main.dart, app.dart
  core/       colours and theme
  models/     Medicine, DoseLog
  providers/  MedicineProvider
  services/   StorageService, NotificationService
  screens/    splash, welcome, home, history
  widgets/    medicine card, add/edit sheet, empty state
```

## How to run
1. Install Flutter, Android Studio and the Android SDK (compileSdk 37). Accept licences: `flutter doctor --android-licenses`
2. Clone the repository and open it in VS Code or Android Studio
3. `flutter pub get`
4. Connect an Android phone (or start an emulator) and run `flutter run`
5. On first launch allow Notifications and "Alarms and reminders" so reminders work

## Build notes
- Gradle downloads the Android NDK (30.0.16248370) and SDK 37 automatically the first time, if they are missing. This can take a while.
- Release APK: `flutter build apk --release` (output: build/app/outputs/flutter-apk/app-release.apk)

## Future work
- Login with cloud sync across devices
- Dark theme
- Multiple times per day in one medicine entry

## Team
- [Member name]
- [Member name]
- [Member name]
