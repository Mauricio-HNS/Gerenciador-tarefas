# Gerenciador de Tarefas

Task manager app built with Flutter for fast day-to-day organization, with a clean dark interface and practical controls for priority, date and time.

## Highlights

- bilingual interface: Portuguese and Italian
- quick task creation flow
- priority system with automatic emphasis on top tasks
- optional alarms
- dark neumorphic visual direction

## Current capabilities

- create and manage up to 30 tasks
- assign date and time
- choose priority levels
- mark tasks as completed
- remove tasks
- surface the top 3 priorities automatically

## Tech stack

- Flutter
- Dart

## Preview

![Tela inicial do app](screenshots/tela-inicial-ios.jpg)

## Run locally

```bash
flutter pub get
flutter run
```

## Build

### Android

```bash
flutter build apk --release
```

### iOS

```bash
flutter build ipa --release
```

## Suggested next improvements

1. local persistence with Hive or SQLite
2. real local notifications
3. filters by status and priority
4. theme variations and settings
