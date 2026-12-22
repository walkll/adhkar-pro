import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_radius.dart';
import '../../../../app/theme/app_shadows.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/utils/hijri_helper.dart';
import '../../../../core/widgets/app_empty_state.dart';
import '../../../../core/widgets/app_loading.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_text.dart';
import '../../data/models/category_model.dart';
import '../../data/models/dhikr_model.dart';
import '../providers/adhkar_providers.dart';
import '../providers/dhikr_progress_controller.dart';
import '../providers/favorite_provider.dart';
import '../widgets/circular_progress_ring.dart';
import '../widgets/share_dhikr_card.dart';

/// Distraction-free interactive dhikr recitation screen featuring a large
/// animated counter button, gradient progress ring, haptics, wakelock,
/// favorites, branded image sharing, and optional audio playback.
class DhikrDetailScreen extends ConsumerStatefulWidget {
  /// Creates a [DhikrDetailScreen] displaying the dhikr identified by [dhikrId].
  const DhikrDetailScreen({
    required this.dhikrId,
    super.key,
  });

  /// Isar primary key of the dhikr to display.
  final int dhikrId;

  @override
  ConsumerState<DhikrDetailScreen> createState() => _DhikrDetailScreenState();
}

class _DhikrDetailScreenState extends ConsumerState<DhikrDetailScreen> {
  double _buttonScale = 1.0;
  AudioPlayer? _audioPlayer;
  bool _isPlayingAudio = false;
  bool _isSharing = false;

  @override
  void initState() {
    super.initState();
    WakelockPlus.enable();
  }

  @override
  void dispose() {
    WakelockPlus.disable();
    _audioPlayer?.dispose();
    super.dispose();
  }

  Future<void> _toggleAudio(String audioAsset) async {
    final player = _audioPlayer ??= AudioPlayer();
    try {
      if (_isPlayingAudio) {
        await player.pause();
        setState(() => _isPlayingAudio = false);
        return;
      }
      if (player.processingState == ProcessingState.idle) {
        await player.setAsset(audioAsset);
        player.playerStateStream.listen((state) {
          if (!mounted) {
            return;
          }
          if (state.processingState == ProcessingState.completed) {
            setState(() => _isPlayingAudio = false);
            player.seek(Duration.zero);
          }
        });
      }
      setState(() => _isPlayingAudio = true);
      await player.play();
    } on Object {
      if (mounted) {
        setState(() => _isPlayingAudio = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تعذّر تشغيل التلاوة الصوتية')),
        );
      }
    }
  }

  Future<void> _onTapCount(DhikrModel dhikr) async {
    setState(() => _buttonScale = 0.95);
    await HapticFeedback.mediumImpact();
    final completed =
        await ref.read(dhikrProgressNotifierProvider(dhikr).notifier).increment();
    if (completed) {
      await HapticFeedback.heavyImpact();
    }
    if (mounted) {
      setState(() => _buttonScale = 1.0);
    }
  }

  Future<void> _shareCard(DhikrModel dhikr, String? categoryName) async {
    if (_isSharing) {
      return;
    }
    setState(() => _isSharing = true);
    try {
      await ShareDhikrCard.shareAsImage(
        dhikr: dhikr,
        categoryName: categoryName,
      );
    } on Object {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تعذّر إنشاء بطاقة المشاركة')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSharing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final dhikrFuture = ref.watch(_dhikrByIdProvider(widget.dhikrId));
    final isFavorite = ref.watch(isDhikrFavoriteProvider(widget.dhikrId));

    return dhikrFuture.when(
      loading: () => const AppScaffold(
        body: Center(child: AppLoading(width: 180, height: 180, radius: 90)),
      ),
      error: (error, _) => AppScaffold(
        body: AppEmptyState(
          icon: Icons.error_outline_rounded,
          title: 'تعذّر تحميل الذكر',
          subtitle: error.toString(),
        ),
      ),
      data: (dhikr) {
        if (dhikr == null) {
          return const AppScaffold(
            body: AppEmptyState(
              icon: Icons.menu_book_outlined,
              title: 'الذكر غير موجود',
            ),
          );
        }

        final progress = ref.watch(dhikrProgressNotifierProvider(dhikr));
        final notifier = ref.read(dhikrProgressNotifierProvider(dhikr).notifier);
        final categories = ref.watch(categoriesProvider).valueOrNull;
        final CategoryModel? category = categories
            ?.where((c) => c.slug == dhikr.categorySlug)
            .cast<CategoryModel?>()
            .firstOrNull;
        final siblings = ref
            .watch(dhikrsByCategoryProvider(dhikr.categorySlug))
            .valueOrNull;
        final nextDhikr = _findNextDhikr(siblings, dhikr.id);

        final remaining =
            (dhikr.repetition - progress.currentCount).clamp(0, dhikr.repetition);
        final currentDigits = toArabicIndicNumerals('${progress.currentCount}');
        final remainingDigits = toArabicIndicNumerals('$remaining');

        return AppScaffold(
          appBar: AppBar(
            leading: IconButton(
              tooltip: 'رجوع',
              icon: const Icon(Icons.arrow_forward_rounded),
              onPressed: () => Navigator.of(context).maybePop(),
            ),
            title: Text(category?.nameAr ?? 'ذِكْر'),
            actions: <Widget>[
              IconButton(
                tooltip: isFavorite ? 'إزالة من المفضلة' : 'إضافة إلى المفضلة',
                icon: Icon(
                  isFavorite ? Icons.star_rounded : Icons.star_border_rounded,
                  color: isFavorite ? AppColors.gold : colors.textSecondary,
                ),
                onPressed: () =>
                    ref.read(favoriteIdsProvider.notifier).toggle(dhikr.id),
              ),
              IconButton(
                tooltip: 'مشاركة البطاقة',
                icon: _isSharing
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.share_rounded),
                onPressed: () => _shareCard(dhikr, category?.nameAr),
              ),
            ],
          ),
          body: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.lg,
              AppSpacing.xl,
            ),
            child: Column(
              children: <Widget>[
                // Top: Progress ring
                CircularProgressRing(
                  current: progress.currentCount,
                  total: dhikr.repetition,
                  size: 168,
                  strokeWidth: 11,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        currentDigits,
                        style: AppTypography.displayLarge.copyWith(
                          color: progress.isCompleted
                              ? colors.success
                              : AppColors.gold,
                          fontSize: 44,
                        ),
                      ),
                      AppText(
                        'من ${toArabicIndicNumerals('${dhikr.repetition}')}',
                        style: AppTextStyle.labelSmall,
                        color: colors.textSecondary,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                AppText(
                  progress.isCompleted
                      ? 'تم بحمد الله'
                      : '$remainingDigits متبقي',
                  style: AppTextStyle.labelMedium,
                  color: progress.isCompleted
                      ? colors.success
                      : colors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
                const SizedBox(height: AppSpacing.lg),

                // Middle: Large readable Amiri text card
                Expanded(
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppSpacing.xxl),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: AppRadius.xxlBorder,
                      border: Border.all(
                        color: progress.isCompleted
                            ? colors.success.withAlpha(110)
                            : AppColors.gold.withAlpha(90),
                      ),
                      boxShadow: AppShadows.soft(color: colors.shadowColor),
                    ),
                    child: Stack(
                      children: <Widget>[
                        Center(
                          child: SingleChildScrollView(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Text(
                                  dhikr.arabicText,
                                  textAlign: TextAlign.center,
                                  style: AppTypography.displaySmall.copyWith(
                                    color: colors.textPrimary,
                                    fontSize: 25,
                                    height: 2.15,
                                  ),
                                ),
                                if (dhikr.reference != null) ...<Widget>[
                                  const SizedBox(height: AppSpacing.xl),
                                  AppText(
                                    dhikr.reference!,
                                    style: AppTextStyle.labelSmall,
                                    color: AppColors.goldDark,
                                    align: TextAlign.center,
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                        if (dhikr.audioAsset != null)
                          PositionedDirectional(
                            top: 0,
                            end: 0,
                            child: IconButton(
                              tooltip:
                                  _isPlayingAudio ? 'إيقاف الصوت' : 'استماع',
                              style: IconButton.styleFrom(
                                backgroundColor: colors.primaryContainer,
                              ),
                              icon: Icon(
                                _isPlayingAudio
                                    ? Icons.pause_rounded
                                    : Icons.play_arrow_rounded,
                                color: colors.primary,
                              ),
                              onPressed: () => _toggleAudio(dhikr.audioAsset!),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),

                // Bottom: Huge tactile action button + optional reset/next row
                AnimatedScale(
                  scale: _buttonScale,
                  duration: const Duration(milliseconds: 110),
                  child: SizedBox(
                    width: double.infinity,
                    height: 80,
                    child: Material(
                      borderRadius: AppRadius.xxlBorder,
                      color: progress.isCompleted
                          ? colors.success
                          : colors.primary,
                      child: InkWell(
                        borderRadius: AppRadius.xxlBorder,
                        onTap: progress.isCompleted
                            ? (nextDhikr != null
                                ? () => Navigator.of(context)
                                    .pushReplacementNamed(
                                    '/dhikr',
                                    arguments: nextDhikr.id,
                                  )
                                : null)
                            : () => _onTapCount(dhikr),
                        onLongPress: progress.currentCount > 0
                            ? () async {
                                await HapticFeedback.lightImpact();
                                await notifier.reset();
                              }
                            : null,
                        child: Center(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Icon(
                                progress.isCompleted
                                    ? (nextDhikr != null
                                        ? Icons.arrow_back_rounded
                                        : Icons.check_circle_rounded)
                                    : Icons.touch_app_rounded,
                                color: Colors.white,
                                size: 28,
                              ),
                              const SizedBox(width: AppSpacing.md),
                              AppText(
                                progress.isCompleted
                                    ? (nextDhikr != null
                                        ? 'تم بحمد الله — التالي'
                                        : 'تم بحمد الله')
                                    : (dhikr.repetition == 1
                                        ? 'أكمل'
                                        : 'اضغط للعدّ'),
                                style: AppTextStyle.titleLarge,
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                if (progress.currentCount > 0) ...<Widget>[
                  const SizedBox(height: AppSpacing.sm),
                  TextButton.icon(
                    onPressed: null,
                    onLongPress: () async {
                      await HapticFeedback.lightImpact();
                      await notifier.reset();
                    },
                    icon: const Icon(Icons.refresh_rounded, size: 16),
                    label: const Text('اضغط مطولاً لتصفير العدّاد'),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  DhikrModel? _findNextDhikr(List<DhikrModel>? items, int currentId) {
    if (items == null || items.isEmpty) {
      return null;
    }
    final index = items.indexWhere((item) => item.id == currentId);
    if (index == -1 || index + 1 >= items.length) {
      return null;
    }
    return items[index + 1];
  }
}

final _dhikrByIdProvider =
    FutureProvider.family<DhikrModel?, int>((ref, dhikrId) {
  final repo = ref.watch(adhkarRepositoryProvider);
  return repo.getById(dhikrId);
});
