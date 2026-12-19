# Aktuel Vitrin — mobile app

Native Android + iOS client for [Aktuel Vitrin](https://aktuel-vitrin.pages.dev) — Turkish supermarket offers in Arabic, English, Turkish and six more languages.

- Architecture and decisions: [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md)
- Review gate (what must pass before a merge): [`docs/REVIEW-GATE.md`](docs/REVIEW-GATE.md)
- Flutter 3.50.3 / Dart 3.14.3, private repo.

## Local development

```bash
flutter pub get
flutter analyze
flutter test
flutter run            # needs a device or emulator
```

## CI

Every pull request runs: secret scan, `dart format` check, `flutter analyze --fatal-infos`, `flutter test --coverage` with a 70% floor, and a debug Android build. iOS compiles only on `main` and on `v*` tags (macOS runner minutes are 10× on private repos).
