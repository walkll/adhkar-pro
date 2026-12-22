import 'package:adhkar_pro/features/notifications/data/models/reminder_model.dart';
import 'package:adhkar_pro/features/notifications/data/repositories/reminder_repository.dart';
import 'package:adhkar_pro/features/notifications/data/services/notification_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ReminderModel', () {
    test('toJson / fromJson round-trip preserves fields', () {
      const model = ReminderModel(
        type: 'evening',
        enabled: false,
        hour: 18,
        minute: 45,
        snoozeEnabled: false,
      );

      final decoded = ReminderModel.fromJson(model.toJson());

      expect(decoded, equals(model));
      expect(decoded.hashCode, equals(model.hashCode));
      expect(decoded.timeOfDay, const TimeOfDay(hour: 18, minute: 45));
    });

    test('fromJson clamps out-of-range hour and minute values', () {
      final decoded = ReminderModel.fromJson(<String, dynamic>{
        'type': 'morning',
        'enabled': true,
        'hour': 99,
        'minute': -5,
      });

      expect(decoded.hour, 23);
      expect(decoded.minute, 0);
      expect(decoded.snoozeEnabled, isTrue);
    });

    test('copyWith updates only requested fields', () {
      final updated = ReminderModel.defaultMorning.copyWith(
        enabled: false,
        hour: 7,
      );

      expect(updated.type, 'morning');
      expect(updated.enabled, isFalse);
      expect(updated.hour, 7);
      expect(updated.minute, 30);
    });
  });

  group('ReminderRepository', () {
    setUp(() {
      SharedPreferences.setMockInitialValues(<String, Object>{});
    });

    test('returns defaults when no saved values exist', () async {
      final prefs = await SharedPreferences.getInstance();
      final repo = ReminderRepository(prefs);

      expect(repo.loadMorning(), ReminderModel.defaultMorning);
      expect(repo.loadEvening(), ReminderModel.defaultEvening);
    });

    test('persists and reloads morning and evening reminders', () async {
      final prefs = await SharedPreferences.getInstance();
      final repo = ReminderRepository(prefs);
      const customMorning = ReminderModel(
        type: 'morning',
        enabled: true,
        hour: 5,
        minute: 15,
      );
      const customEvening = ReminderModel(
        type: 'evening',
        enabled: false,
        hour: 19,
        minute: 0,
        snoozeEnabled: false,
      );

      await repo.saveMorning(customMorning);
      await repo.saveEvening(customEvening);

      expect(repo.loadMorning(), customMorning);
      expect(repo.loadEvening(), customEvening);
    });

    test('falls back to defaults on corrupted JSON payload', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'adhkar_pro_reminder_morning': '{invalid-json',
      });
      final prefs = await SharedPreferences.getInstance();
      final repo = ReminderRepository(prefs);

      expect(repo.loadMorning(), ReminderModel.defaultMorning);
    });
  });

  group('NotificationService', () {
    const channel = MethodChannel('dexterous.com/flutter/local_notifications');
    final recordedCalls = <MethodCall>[];

    setUp(() {
      recordedCalls.clear();
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
        recordedCalls.add(call);
        return true;
      });
    });

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    });

    test('exposes stable Android notification channel metadata', () {
      expect(NotificationService.channelId, 'adhkar_reminders');
      expect(NotificationService.channelName, isNotEmpty);
      expect(NotificationService.channelDescription, isNotEmpty);
    });

    test('cancel and cancelAll invoke local notifications platform channel',
        () async {
      await NotificationService.instance.cancel(101);
      await NotificationService.instance.cancelAll();

      expect(
        recordedCalls.map((c) => c.method).toList(),
        containsAll(<String>['cancel', 'cancelAll']),
      );
    });
  });
}
