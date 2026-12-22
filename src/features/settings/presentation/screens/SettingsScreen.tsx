import React, { useState } from 'react';
import { Bell, BookOpen, Compass, Info, ShieldCheck, Trash2 } from 'lucide-react';
import { FONT_SIZE_SCALES } from '../../../../core/constants/assets';
import { STRINGS } from '../../../../core/constants/strings';
import type { FontSizePreset, ThemeMode } from '../../../../core/types';
import { useAppState } from '../../../../shared/context/AppStateContext';

interface SettingsScreenProps {
  onOpenOnboarding: () => void;
}

export const SettingsScreen: React.FC<SettingsScreenProps> = ({ onOpenOnboarding }) => {
  const {
    state,
    setTheme,
    setFontSize,
    setLanguage,
    updateSettings,
    updateNotifications,
    triggerPreviewReminder,
    resetAllData,
  } = useAppState();

  const lang = state.settings.language;
  const t = STRINGS[lang];

  const [showResetModal, setShowResetModal] = useState(false);
  const [showAboutModal, setShowAboutModal] = useState(false);
  const [permissionNote, setPermissionNote] = useState<string | null>(null);

  const themes: Array<{ id: ThemeMode; label: string }> = [
    { id: 'light', label: t.themeLight },
    { id: 'dark', label: t.themeDark },
    { id: 'amoled', label: t.themeAmoled },
    { id: 'system', label: t.themeSystem },
  ];

  const fontSizes: FontSizePreset[] = ['small', 'medium', 'large', 'xl'];

  const handleRequestPermission = async () => {
    if (typeof Notification === 'undefined') {
      setPermissionNote(
        lang === 'ar'
          ? 'المتصفح لا يدعم إشعارات النظام، ولكن ستعمل التنبيهات الداخلية داخل التطبيق.'
          : 'Browser notifications are unavailable here; in-app reminders will still work.'
      );
      return;
    }
    try {
      const result = await Notification.requestPermission();
      updateNotifications({ permissionGranted: result === 'granted' });
      setPermissionNote(
        result === 'granted'
          ? lang === 'ar'
            ? 'تم منح إذن الإشعارات بنجاح.'
            : 'Notification permission granted.'
          : lang === 'ar'
          ? 'لم يُمنح الإذن. ستظهر لك التنبيهات داخل التطبيق.'
          : 'Permission declined. In-app reminders remain active.'
      );
    } catch {
      setPermissionNote(
        lang === 'ar'
          ? 'تم تفعيل التنبيهات الداخلية داخل التطبيق.'
          : 'In-app reminders are enabled.'
      );
    }
  };

  return (
    <div className="space-y-8 animate-soft-enter max-w-3xl">
      <div>
        <h1 className="font-display text-3xl font-bold text-primary">{t.settingsTitle}</h1>
        <p className="text-xs text-muted mt-1">{t.privacyNote}</p>
      </div>

      {/* Appearance & Theme */}
      <section className="rounded-2xl bg-surface border border-hairline p-5 sm:p-6 space-y-5">
        <div className="space-y-3">
          <h2 className="text-sm font-bold text-primary">{t.appearance}</h2>
          <div className="grid grid-cols-2 sm:grid-cols-4 gap-2">
            {themes.map((item) => {
              const active = state.settings.theme === item.id;
              return (
                <button
                  key={item.id}
                  type="button"
                  onClick={() => setTheme(item.id)}
                  className={`min-h-[44px] px-3 rounded-xl text-xs font-semibold transition-colors whitespace-nowrap ${
                    active
                      ? 'bg-emerald-brand text-white'
                      : 'bg-surface-subtle text-secondary hover:text-primary'
                  }`}
                >
                  {item.label}
                </button>
              );
            })}
          </div>
        </div>

        {/* Language */}
        <div className="pt-4 border-t border-hairline flex flex-col sm:flex-row sm:items-center justify-between gap-3">
          <span className="text-sm font-semibold text-primary">{t.language}</span>
          <div className="inline-flex items-center gap-1 p-1 rounded-xl bg-surface-subtle self-start">
            <button
              type="button"
              onClick={() => setLanguage('ar')}
              className={`min-h-[38px] px-4 rounded-lg text-xs font-semibold transition-colors ${
                lang === 'ar' ? 'bg-surface text-primary shadow-sm' : 'text-secondary'
              }`}
            >
              العربية
            </button>
            <button
              type="button"
              onClick={() => setLanguage('en')}
              className={`min-h-[38px] px-4 rounded-lg text-xs font-semibold transition-colors ${
                lang === 'en' ? 'bg-surface text-primary shadow-sm' : 'text-secondary'
              }`}
            >
              English
            </button>
          </div>
        </div>

        {/* Arabic Font Size with live preview */}
        <div className="pt-4 border-t border-hairline space-y-3">
          <h2 className="text-sm font-semibold text-primary">{t.fontSize}</h2>
          <div className="grid grid-cols-4 gap-2">
            {fontSizes.map((sz) => {
              const active = state.settings.fontSize === sz;
              return (
                <button
                  key={sz}
                  type="button"
                  onClick={() => setFontSize(sz)}
                  className={`min-h-[42px] px-2 rounded-xl text-xs font-semibold transition-colors whitespace-nowrap ${
                    active
                      ? 'bg-emerald-brand text-white'
                      : 'bg-surface-subtle text-secondary hover:text-primary'
                  }`}
                >
                  {lang === 'ar' ? FONT_SIZE_SCALES[sz].label : FONT_SIZE_SCALES[sz].labelEn}
                </button>
              );
            })}
          </div>
          <div className="rounded-xl bg-surface-subtle p-4">
            <p
              className={`font-arabic-body text-primary ${FONT_SIZE_SCALES[state.settings.fontSize].arabic}`}
              dir="rtl"
            >
              ﴿أَلَا بِذِكْرِ اللَّهِ تَطْمَئِنُّ الْقُلُوبُ﴾
            </p>
          </div>
        </div>
      </section>

      {/* Display & Audio Toggles */}
      <section className="rounded-2xl bg-surface border border-hairline divide-y divide-hairline overflow-hidden">
        <div className="px-5 py-4 text-sm font-bold text-primary">{t.displayOptions}</div>
        {[
          {
            label: t.showTranslation,
            value: state.settings.showTranslation,
            onToggle: () => updateSettings({ showTranslation: !state.settings.showTranslation }),
          },
          {
            label: t.showTransliteration,
            value: state.settings.showTransliteration,
            onToggle: () =>
              updateSettings({ showTransliteration: !state.settings.showTransliteration }),
          },
          {
            label: t.haptics,
            value: state.settings.hapticsEnabled,
            onToggle: () => updateSettings({ hapticsEnabled: !state.settings.hapticsEnabled }),
          },
          {
            label: t.soundEffects,
            value: state.settings.soundEnabled,
            onToggle: () => updateSettings({ soundEnabled: !state.settings.soundEnabled }),
          },
        ].map((row) => (
          <div key={row.label} className="px-5 py-3.5 flex items-center justify-between gap-4">
            <span className="text-sm text-primary">{row.label}</span>
            <button
              type="button"
              role="switch"
              aria-checked={row.value}
              onClick={row.onToggle}
              className={`w-12 h-7 rounded-full transition-colors p-0.5 shrink-0 ${
                row.value ? 'bg-emerald-brand' : 'bg-black/15 dark:bg-white/20'
              }`}
            >
              <span
                className={`block w-6 h-6 rounded-full bg-white shadow transition-transform ${
                  row.value
                    ? lang === 'ar'
                      ? '-translate-x-5'
                      : 'translate-x-5'
                    : 'translate-x-0'
                }`}
              />
            </button>
          </div>
        ))}
      </section>

      {/* Daily Reminders */}
      <section className="rounded-2xl bg-surface border border-hairline p-5 sm:p-6 space-y-4">
        <div className="flex items-center justify-between gap-4">
          <div className="flex items-center gap-2 text-sm font-bold text-primary">
            <Bell className="w-4 h-4 text-gold-brand" />
            <h2>{t.notifications}</h2>
          </div>
          <button
            type="button"
            role="switch"
            aria-checked={state.settings.notifications.enabled}
            onClick={() =>
              updateNotifications({ enabled: !state.settings.notifications.enabled })
            }
            className={`w-12 h-7 rounded-full transition-colors p-0.5 shrink-0 ${
              state.settings.notifications.enabled
                ? 'bg-emerald-brand'
                : 'bg-black/15 dark:bg-white/20'
            }`}
          >
            <span
              className={`block w-6 h-6 rounded-full bg-white shadow transition-transform ${
                state.settings.notifications.enabled
                  ? lang === 'ar'
                    ? '-translate-x-5'
                    : 'translate-x-5'
                  : 'translate-x-0'
              }`}
            />
          </button>
        </div>

        <div className="grid grid-cols-1 sm:grid-cols-3 gap-3">
          {[
            {
              label: t.morningReminder,
              value: state.settings.notifications.morningTime,
              onChange: (val: string) => updateNotifications({ morningTime: val }),
            },
            {
              label: t.eveningReminder,
              value: state.settings.notifications.eveningTime,
              onChange: (val: string) => updateNotifications({ eveningTime: val }),
            },
            {
              label: t.sleepReminder,
              value: state.settings.notifications.sleepTime,
              onChange: (val: string) => updateNotifications({ sleepTime: val }),
            },
          ].map((item) => (
            <label key={item.label} className="space-y-1.5 block">
              <span className="text-xs text-secondary block">{item.label}</span>
              <input
                type="time"
                value={item.value}
                onChange={(e) => item.onChange(e.target.value)}
                className="w-full min-h-[44px] px-3 rounded-xl bg-surface-subtle border border-hairline text-sm tabular-nums text-primary focus:outline-none focus:border-emerald-700"
              />
            </label>
          ))}
        </div>

        <div className="flex flex-wrap items-center gap-2 pt-1">
          <button
            type="button"
            onClick={handleRequestPermission}
            className="min-h-[40px] px-4 rounded-xl bg-surface-subtle hover:bg-emerald-soft text-xs font-semibold text-primary transition-colors"
          >
            {t.requestPermission}
          </button>
          <button
            type="button"
            onClick={() => triggerPreviewReminder('morning')}
            className="min-h-[40px] px-4 rounded-xl bg-gold-soft text-xs font-semibold text-gold-brand transition-colors"
          >
            {t.testReminder}
          </button>
        </div>

        {permissionNote && <p className="text-xs text-muted">{permissionNote}</p>}
      </section>

      {/* Data, Tour, About & Privacy */}
      <section className="rounded-2xl bg-surface border border-hairline divide-y divide-hairline overflow-hidden">
        <button
          type="button"
          onClick={onOpenOnboarding}
          className="w-full px-5 py-4 flex items-center justify-between gap-3 text-start hover:bg-surface-subtle transition-colors"
        >
          <span className="inline-flex items-center gap-2.5 text-sm font-medium text-primary">
            <Compass className="w-4 h-4 text-emerald-brand" />
            {t.appTour}
          </span>
        </button>

        <button
          type="button"
          onClick={() => setShowAboutModal(true)}
          className="w-full px-5 py-4 flex items-center justify-between gap-3 text-start hover:bg-surface-subtle transition-colors"
        >
          <span className="inline-flex items-center gap-2.5 text-sm font-medium text-primary">
            <Info className="w-4 h-4 text-gold-brand" />
            {t.aboutApp}
          </span>
        </button>

        <button
          type="button"
          onClick={() => setShowResetModal(true)}
          className="w-full px-5 py-4 flex items-center justify-between gap-3 text-start hover:bg-red-500/8 transition-colors"
        >
          <span className="inline-flex items-center gap-2.5 text-sm font-medium text-red-600 dark:text-red-400">
            <Trash2 className="w-4 h-4" />
            {t.resetAllData}
          </span>
        </button>
      </section>

      {/* Reset All Data Modal */}
      {showResetModal && (
        <div className="fixed inset-0 z-50 flex items-center justify-center p-4 bg-black/55 backdrop-blur-sm animate-modal-fade">
          <div className="w-full max-w-sm rounded-3xl bg-surface border border-hairline p-6 space-y-4 animate-modal-rise">
            <h3 className="text-lg font-bold text-primary">{t.resetAllConfirmTitle}</h3>
            <p className="text-sm text-secondary leading-relaxed">{t.resetAllConfirmBody}</p>
            <div className="flex items-center gap-2 pt-2">
              <button
                type="button"
                onClick={() => {
                  resetAllData();
                  setShowResetModal(false);
                }}
                className="flex-1 min-h-[44px] rounded-xl bg-red-600 text-white text-sm font-semibold"
              >
                {t.confirm}
              </button>
              <button
                type="button"
                onClick={() => setShowResetModal(false)}
                className="flex-1 min-h-[44px] rounded-xl bg-surface-subtle text-primary text-sm font-medium"
              >
                {t.cancel}
              </button>
            </div>
          </div>
        </div>
      )}

      {/* About & Privacy Modal */}
      {showAboutModal && (
        <div
          className="fixed inset-0 z-50 flex items-center justify-center p-4 bg-black/55 backdrop-blur-sm animate-modal-fade"
          onClick={() => setShowAboutModal(false)}
        >
          <div
            className="w-full max-w-md rounded-3xl bg-surface border border-hairline p-6 space-y-4 animate-modal-rise"
            onClick={(e) => e.stopPropagation()}
          >
            <div className="flex items-center gap-3">
              <div className="w-11 h-11 rounded-2xl bg-emerald-soft text-emerald-brand flex items-center justify-center">
                <BookOpen className="w-5 h-5" />
              </div>
              <div>
                <h3 className="font-display text-xl font-bold text-primary">{t.appName}</h3>
                <p className="text-xs text-muted">{t.appTitleArabic}</p>
              </div>
            </div>
            <div className="space-y-3 text-sm text-secondary leading-relaxed">
              <p className="flex items-start gap-2">
                <ShieldCheck className="w-4 h-4 text-emerald-brand shrink-0 mt-1" />
                <span>{t.privacyNote}</span>
              </p>
              <p className="text-xs text-muted">
                {lang === 'ar'
                  ? 'المصدر الرئيسي للأذكار والأدعية: كتاب حصن المسلم من أذكار الكتاب والسنة للشيخ سعيد بن علي بن وهف القحطاني رحمه الله، والقرآن الكريم، والكتب الصحيحة.'
                  : 'Primary source: Hisn Almuslim (Fortress of the Muslim) by Sheikh Saeed bin Ali bin Wahf Al-Qahtani, the Holy Quran, and authentic Hadith collections.'}
              </p>
            </div>
            <button
              type="button"
              onClick={() => setShowAboutModal(false)}
              className="w-full min-h-[44px] rounded-xl bg-emerald-brand text-white text-sm font-semibold"
            >
              {t.close}
            </button>
          </div>
        </div>
      )}
    </div>
  );
};
