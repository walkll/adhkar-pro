import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/main_shell.dart';
import 'app/theme/app_theme.dart';
import 'app/theme/theme_provider.dart';
import 'features/adhkar/data/datasources/isar_database.dart';
import 'features/adhkar/data/datasources/local_seed_loader.dart';
import 'features/adhkar/presentation/screens/category_screen.dart';
import 'features/adhkar/presentation/screens/dhikr_detail_screen.dart';
import 'features/adhkar/presentation/screens/search_screen.dart';
import 'features/home_widget/data/services/home_widget_service.dart';
import 'features/notifications/data/services/notification_service.dart';
import 'features/notifications/presentation/screens/notification_settings_screen.dart';
import 'features/onboarding/presentation/screens/onboarding_screen.dart';
import 'features/settings/presentation/screens/settings_screen.dart';
import 'features/statistics/data/services/streak_service.dart';
import 'features/statistics/presentation/screens/statistics_screen.dart';
import 'features/tasbeeh/presentation/screens/tasbeeh_screen.dart';

/// Root navigator key used by notification tap deep-links.
final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
  await IsarDatabase.init();
  await LocalSeedLoader.loadIfEmpty();
  await StreakService(prefs).resetIfMissedDay();
  await NotificationService.instance.init(navigatorKey: rootNavigatorKey);
  await HomeWidgetService.init();

  final hasSeenOnboarding = prefs.getBool(kHasSeenOnboardingKey) ?? false;

  runApp(
    ProviderScope(
      overrides: <Override>[
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: AdhkarProApp(initialRoute: hasSeenOnboarding ? '/' : '/onboarding'),
    ),
  );
}

/// Root application widget configuring themes, RTL directionality, and routes.
class AdhkarProApp extends ConsumerWidget {
  /// Creates [AdhkarProApp].
  const AdhkarProApp({
    super.key,
    this.initialRoute = '/',
  });

  /// Initial named route (`'/'` or `'/onboarding'` on first launch).
  final String initialRoute;

  Route<dynamic> _onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case '/onboarding':
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const OnboardingScreen(),
        );
      case '/category':
        final slug = settings.arguments as String? ?? 'morning';
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => CategoryScreen(categorySlug: slug),
        );
      case '/dhikr':
        final dhikrId = settings.arguments as int? ?? 1;
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => DhikrDetailScreen(dhikrId: dhikrId),
        );
      case '/search':
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const SearchScreen(),
        );
      case '/tasbeeh':
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const TasbeehScreen(),
        );
      case '/statistics':
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const StatisticsScreen(),
        );
      case '/notifications':
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const NotificationSettingsScreen(),
        );
      case '/settings':
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const SettingsScreen(),
        );
      case '/':
      default:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const MainShell(),
        );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appThemeMode = ref.watch(themeModeProvider);

    return MaterialApp(
      title: 'Adhkar Pro',
      navigatorKey: rootNavigatorKey,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: appThemeMode.darkThemeData,
      themeMode: appThemeMode.toThemeMode,
      onGenerateRoute: _onGenerateRoute,
      initialRoute: initialRoute,
      builder: (context, child) => Directionality(
        textDirection: TextDirection.rtl,
        child: child ?? const SizedBox.shrink(),
      ),
    );
  }
}
