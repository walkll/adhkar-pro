import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/utils/hijri_helper.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_divider.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_text.dart';
import '../../data/models/reminder_model.dart';
import '../providers/notification_providers.dart';

/// Settings screen allowing users to configure Morning/Evening reminders,
/// custom times, snooze preference, and test instant notifications.
class NotificationSettingsScreen extends ConsumerWidget {
  /// Creates a [NotificationSettingsScreen].
  const NotificationSettingsScreen({super.key});

  String _formatTime(TimeOfDay time) {
    final period = time.hour >= 12 ? 'م' : 'ص';
    final h12 = time.hour % 12 == 0 ? 12 : time.hour % 12;
    final mPad = time.minute.toString().padLeft(2, '0');
    return '${toArabicIndicNumerals('$h12:$mPad')} $period';
  }

  Future<void> _pickTime({
    required BuildContext context,
    required WidgetRef ref,
    required ReminderModel model,
    required bool isMorning,
  }) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: model.timeOfDay,
    );
    if (picked == null) {
      return;
    }
    await ref.read(remindersProvider.notifier).setTime(
          isMorning: isMorning,
          time: picked,
        );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final reminders = ref.watch(remindersProvider);
    final notifier = ref.read(remindersProvider.notifier);
    final scheduler = ref.read(notificationSchedulerProvider);

    return AppScaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'رجوع',
          icon: const Icon(Icons.arrow_forward_rounded),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: const Text('إعدادات التذكير'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: <Widget>[
          _ReminderCard(
            title: 'أذكار الصباح',
            subtitle: 'تذكير يومي: ${_formatTime(reminders.morning.timeOfDay)}',
            icon: Icons.wb_sunny_outlined,
            reminder: reminders.morning,
            onToggle: (val) => notifier.updateMorning(
              reminders.morning.copyWith(enabled: val),
            ),
            onToggleSnooze: (val) => notifier.updateMorning(
              reminders.morning.copyWith(snoozeEnabled: val),
            ),
            onPickTime: () => _pickTime(
              context: context,
              ref: ref,
              model: reminders.morning,
              isMorning: true,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          _ReminderCard(
            title: 'أذكار المساء',
            subtitle: 'تذكير يومي: ${_formatTime(reminders.evening.timeOfDay)}',
            icon: Icons.nights_stay_outlined,
            reminder: reminders.evening,
            onToggle: (val) => notifier.updateEvening(
              reminders.evening.copyWith(enabled: val),
            ),
            onToggleSnooze: (val) => notifier.updateEvening(
              reminders.evening.copyWith(snoozeEnabled: val),
            ),
            onPickTime: () => _pickTime(
              context: context,
              ref: ref,
              model: reminders.evening,
              isMorning: false,
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),
          AppButton(
            label: 'إرسال تنبيه تجريبي',
            icon: Icons.notifications_active_outlined,
            variant: AppButtonVariant.secondary,
            fullWidth: true,
            onPressed: () async {
              await scheduler.sendPreview(categorySlug: 'morning');
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('تم إرسال تنبيه تجريبي')),
                );
              }
            },
          ),
          const SizedBox(height: AppSpacing.md),
          AppText(
            'تُجدول التنبيهات محلياً حسب منطقتك الزمنية دون الحاجة للاتصال بالإنترنت.',
            style: AppTextStyle.labelSmall,
            color: colors.textSecondary,
            align: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _ReminderCard extends StatelessWidget {
  const _ReminderCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.reminder,
    required this.onToggle,
    required this.onToggleSnooze,
    required this.onPickTime,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final ReminderModel reminder;
  final ValueChanged<bool> onToggle;
  final ValueChanged<bool> onToggleSnooze;
  final VoidCallback onPickTime;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(icon, color: colors.accent),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    AppText(title, style: AppTextStyle.titleMedium),
                    AppText(
                      subtitle,
                      style: AppTextStyle.labelSmall,
                      color: colors.textSecondary,
                    ),
                  ],
                ),
              ),
              Switch(
                value: reminder.enabled,
                activeColor: colors.primary,
                onChanged: onToggle,
              ),
            ],
          ),
          if (reminder.enabled) ...<Widget>[
            const AppDivider(height: AppSpacing.xl),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                const AppText('وقت التذكير', style: AppTextStyle.labelMedium),
                TextButton.icon(
                  onPressed: onPickTime,
                  icon: const Icon(Icons.schedule_rounded, size: 18),
                  label: const Text('تغيير الوقت'),
                ),
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                const AppText(
                  'تفعيل التأجيل (10 دقائق)',
                  style: AppTextStyle.labelMedium,
                ),
                Switch(
                  value: reminder.snoozeEnabled,
                  activeColor: colors.primary,
                  onChanged: onToggleSnooze,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
