# Adhkar Pro — Testing & Coverage Guide

## 1. Install test dependencies
```bash
flutter pub add --dev mocktail integration_test flutter_lints:^5.0.0
```

## 2. Generate Isar code (required before tests)
```bash
dart run build_runner build --delete-conflicting-outputs
```

## 3. Run unit & widget tests
```bash
flutter test test/unit test/widget
```

## 4. Run with coverage
```bash
# Direct command
flutter test test/unit test/widget --coverage

# Or use helper script (strips *.g.dart / *.freezed.dart and builds HTML report if genhtml is installed)
bash scripts/coverage.sh
```

## 5. Run integration test
```bash
flutter test test/integration/app_flow_test.dart
```

For device/emulator execution:
```bash
flutter test test/integration/app_flow_test.dart -d <device_id>
```

## 6. Test Layout
- `test/helpers/` — isolated temp-dir Isar setup/teardown (`test_isar.dart`) and reusable seed fixtures (`test_data.dart`)
- `test/unit/services/` — `StreakService`, `ReminderModel`, `ReminderRepository`, `NotificationService`
- `test/unit/repositories/` — Isar-backed `AdhkarRepositoryImpl` and `StatisticsRepositoryImpl`
- `test/unit/utils/` — `date_utils` and `hijri_helper`
- `test/unit/controllers/` — `DhikrProgressNotifier` and `TasbeehController` (mocked with `mocktail`)
- `test/widget/widgets/` — `AppButton`, `CircularProgressRing`, `DhikrListItem`
- `test/widget/screens/` — `HomeScreen` (loading, loaded, empty, error)
- `test/integration/` — full onboarding → home → category → detail → streak → tasbeeh → statistics flow

## 7. CI Workflow
`.github/workflows/ci.yml` runs formatting verification, `flutter analyze --fatal-infos`, unit/widget tests with coverage, `lcov` filtering, and an Android debug APK build on every push and pull request.
