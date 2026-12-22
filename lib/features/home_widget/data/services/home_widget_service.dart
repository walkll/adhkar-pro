import 'package:home_widget/home_widget.dart';

/// Synchronizes daily adhkar progress and streak count with the Android/iOS
/// Home Screen Widget (`home_widget`).
class HomeWidgetService {
  HomeWidgetService._();

  /// Shared iOS App Group identifier configured in Xcode.
  static const String iosAppGroupId = 'group.com.adhkarpro.app';

  /// Native Android AppWidgetProvider class name.
  static const String androidWidgetName = 'AdhkarWidgetProvider';

  /// Native iOS WidgetKit kind name.
  static const String iosWidgetName = 'AdhkarWidget';

  /// Initializes the widget App Group on iOS.
  static Future<void> init() async {
    try {
      await HomeWidget.setAppGroupId(iosAppGroupId);
    } on Object {
      // Safely ignore on unsupported targets (e.g. desktop tests).
    }
  }

  /// Pushes the latest daily progress and streak values to the native widget.
  static Future<void> updateDailyProgress({
    required int completedCategories,
    required int totalCategories,
    required int streakCount,
  }) async {
    try {
      await Future.wait<bool?>(<Future<bool?>>[
        HomeWidget.saveWidgetData<String>(
          'daily_progress_text',
          '$completedCategories/$totalCategories أذكار',
        ),
        HomeWidget.saveWidgetData<int>(
          'completed_categories',
          completedCategories,
        ),
        HomeWidget.saveWidgetData<int>('total_categories', totalCategories),
        HomeWidget.saveWidgetData<int>('streak_count', streakCount),
      ]);
      await HomeWidget.updateWidget(
        androidName: androidWidgetName,
        iOSName: iosWidgetName,
      );
    } on Object {
      // Gracefully skip if native widget provider isn't installed yet.
    }
  }
}
