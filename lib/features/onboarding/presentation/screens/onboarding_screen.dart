import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/theme_provider.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_text.dart';

/// Storage key recording whether the user completed the 3-slide onboarding.
const String kHasSeenOnboardingKey = 'adhkar_pro_has_seen_onboarding';

/// Serene 3-slide onboarding screen using `smooth_page_indicator`.
class OnboardingScreen extends ConsumerStatefulWidget {
  /// Creates an [OnboardingScreen].
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _pageIndex = 0;

  static const List<({IconData icon, String title, String subtitle})> _slides =
      <({IconData icon, String title, String subtitle})>[
    (
      icon: Icons.menu_book_rounded,
      title: 'أذكار أصيلة من حصن المسلم',
      subtitle:
          'أكثر من ١٦٥ ذكراً ودعاءً مضبوطاً بالشكل وموثقاً بالمصادر الصحيحة، تعمل بالكامل بدون إنترنت.',
    ),
    (
      icon: Icons.local_fire_department_rounded,
      title: 'مسبحة وسلاسل مواظبة',
      subtitle:
          'عدّاد تسبيح هادئ مع اهتزاز لمسي، وإحصائيات أسبوعية وشهرية تعينك على الثبات اليومي.',
    ),
    (
      icon: Icons.shield_outlined,
      title: 'خصوصية تامة وتذكير لطيف',
      subtitle:
          'بدون إعلانات أو تتبع. خصّص أوقات التنبيه الصباحي والمسائي والمظهر الفاتح أو AMOLED.',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setBool(kHasSeenOnboardingKey, true);
    if (!mounted) {
      return;
    }
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).pushReplacementNamed('/');
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isLast = _pageIndex == _slides.length - 1;

    return AppScaffold(
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          children: <Widget>[
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton(
                onPressed: _finish,
                child: const Text('تخطي'),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _slides.length,
                onPageChanged: (idx) => setState(() => _pageIndex = idx),
                itemBuilder: (context, index) {
                  final slide = _slides[index];
                  return Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      AppIcon(
                        slide.icon,
                        size: 52,
                        color: colors.primary,
                        backgroundColor: colors.primaryContainer,
                        containerStyle: AppIconContainerStyle.circle,
                        containerSize: 120,
                      ),
                      const SizedBox(height: AppSpacing.xxxl),
                      AppText(
                        slide.title,
                        style: AppTextStyle.displaySmall,
                        align: TextAlign.center,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 320),
                        child: AppText(
                          slide.subtitle,
                          style: AppTextStyle.bodyMedium,
                          color: colors.textSecondary,
                          align: TextAlign.center,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            SmoothPageIndicator(
              controller: _pageController,
              count: _slides.length,
              effect: ExpandingDotsEffect(
                activeDotColor: colors.primary,
                dotColor: colors.border,
                dotHeight: 8,
                dotWidth: 8,
                expansionFactor: 3,
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),
            AppButton(
              label: isLast ? 'ابدأ الآن' : 'التالي',
              fullWidth: true,
              size: AppButtonSize.lg,
              onPressed: () {
                if (isLast) {
                  _finish();
                } else {
                  _pageController.nextPage(
                    duration: const Duration(milliseconds: 280),
                    curve: Curves.easeOutCubic,
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
