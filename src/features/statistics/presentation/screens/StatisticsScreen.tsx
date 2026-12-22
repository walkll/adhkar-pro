import React, { useMemo, useState } from 'react';
import { Award, Clock, Flame, Hash, Trophy } from 'lucide-react';
import { STRINGS } from '../../../../core/constants/strings';
import { getLastNDaysKeys, getWeekdayShortLabel } from '../../../../core/utils/dateUtils';
import { useAppState } from '../../../../shared/context/AppStateContext';
import { getDhikrById } from '../../../adhkar/data';

export const StatisticsScreen: React.FC = () => {
  const { state, todayCompletedCategoriesCount } = useAppState();
  const lang = state.settings.language;
  const t = STRINGS[lang];
  const [hoveredDay, setHoveredDay] = useState<string | null>(null);

  const last7Keys = useMemo(() => getLastNDaysKeys(7), []);
  const last30Keys = useMemo(() => getLastNDaysKeys(30), []);

  const weeklyData = useMemo(() => {
    return last7Keys.map((key) => {
      const rec = state.dailyRecords[key];
      return {
        key,
        label: getWeekdayShortLabel(key, lang),
        adhkar: rec?.adhkarCompletedCount ?? 0,
        tasbeeh: rec?.tasbeehCount ?? 0,
      };
    });
  }, [last7Keys, state.dailyRecords, lang]);

  const maxWeekly = Math.max(5, ...weeklyData.map((d) => d.adhkar));

  const totalAdhkarCompleted = useMemo(() => {
    return Object.values(state.dhikrCompletionCounts).reduce((sum, n) => sum + n, 0);
  }, [state.dhikrCompletionCounts]);

  const totalMinutes = useMemo(() => {
    return Math.round(
      Object.values(state.dailyRecords).reduce((sum, r) => sum + (r.minutesSpent ?? 0), 0)
    );
  }, [state.dailyRecords]);

  const mostCompletedDhikr = useMemo(() => {
    let bestId: string | null = null;
    let bestCount = 0;
    for (const [id, cnt] of Object.entries(state.dhikrCompletionCounts)) {
      if (cnt > bestCount) {
        bestCount = cnt;
        bestId = id;
      }
    }
    if (!bestId) return null;
    const item = getDhikrById(bestId);
    return item ? { item, count: bestCount } : null;
  }, [state.dhikrCompletionCounts]);

  const heatmapCellColor = (score: number): string => {
    if (score === 0) return 'bg-black/[0.06] dark:bg-white/[0.08]';
    if (score <= 2) return 'bg-[#0F5132]/30 dark:bg-[#1E8A56]/35';
    if (score <= 6) return 'bg-[#0F5132]/60 dark:bg-[#1E8A56]/65';
    return 'bg-[#0F5132] dark:bg-[#22A06B]';
  };

  return (
    <div className="space-y-8 animate-soft-enter">
      <div>
        <h1 className="font-display text-3xl font-bold text-primary">{t.statsTitle}</h1>
        <p className="text-xs text-muted mt-1">
          {lang === 'ar'
            ? 'جميع الإحصائيات تُحسب محلياً على جهازك فقط.'
            : 'All statistics are computed privately on your device.'}
        </p>
      </div>

      {/* KPI Summary Row */}
      <section className="grid grid-cols-2 lg:grid-cols-4 gap-3 sm:gap-4">
        <div className="rounded-2xl bg-surface border border-hairline p-5 space-y-2">
          <Flame className="w-5 h-5 text-gold-brand" />
          <p className="text-xs text-muted">{t.currentStreak}</p>
          <p className="text-2xl sm:text-3xl font-bold tabular-nums text-primary">
            {state.streak.current} <span className="text-xs font-medium text-muted">{t.days}</span>
          </p>
        </div>

        <div className="rounded-2xl bg-surface border border-hairline p-5 space-y-2">
          <Trophy className="w-5 h-5 text-gold-brand" />
          <p className="text-xs text-muted">{t.bestStreak}</p>
          <p className="text-2xl sm:text-3xl font-bold tabular-nums text-primary">
            {state.streak.best} <span className="text-xs font-medium text-muted">{t.days}</span>
          </p>
        </div>

        <div className="rounded-2xl bg-surface border border-hairline p-5 space-y-2">
          <Hash className="w-5 h-5 text-emerald-brand" />
          <p className="text-xs text-muted">{t.totalTasbeeh}</p>
          <p className="text-2xl sm:text-3xl font-bold tabular-nums text-primary">
            {state.totalTasbeehCount}
          </p>
        </div>

        <div className="rounded-2xl bg-surface border border-hairline p-5 space-y-2">
          <Clock className="w-5 h-5 text-emerald-brand" />
          <p className="text-xs text-muted">{t.timeSpent}</p>
          <p className="text-2xl sm:text-3xl font-bold tabular-nums text-primary">
            {totalMinutes} <span className="text-xs font-medium text-muted">{t.minutes}</span>
          </p>
        </div>
      </section>

      {/* Weekly Bar Chart + Monthly Heatmap */}
      <section className="grid grid-cols-1 lg:grid-cols-12 gap-6">
        <div className="lg:col-span-7 rounded-2xl bg-surface border border-hairline p-6 space-y-5">
          <div className="flex items-center justify-between gap-4">
            <h2 className="text-base font-bold text-primary">{t.weeklyActivity}</h2>
            <span className="text-xs text-muted tabular-nums">
              {totalAdhkarCompleted} {t.adhkarLabel}
            </span>
          </div>

          <div className="h-[220px] flex items-end justify-between gap-2 sm:gap-4 pt-6 pb-2 px-1">
            {weeklyData.map((d) => {
              const heightPct = Math.max(4, Math.round((d.adhkar / maxWeekly) * 100));
              const isHovered = hoveredDay === d.key;
              return (
                <div
                  key={d.key}
                  onMouseEnter={() => setHoveredDay(d.key)}
                  onMouseLeave={() => setHoveredDay(null)}
                  className="flex-1 h-full flex flex-col items-center justify-end gap-2 group"
                >
                  <span
                    className={`text-[11px] font-semibold tabular-nums transition-opacity ${
                      d.adhkar > 0 || isHovered ? 'opacity-100 text-primary' : 'opacity-0'
                    }`}
                  >
                    {d.adhkar}
                  </span>
                  <div className="w-full max-w-[44px] flex-1 flex items-end">
                    <div
                      className="w-full rounded-t-xl transition-all duration-300"
                      style={{
                        height: `${heightPct}%`,
                        backgroundColor:
                          d.adhkar === 0
                            ? 'rgba(128, 128, 128, 0.14)'
                            : isHovered
                            ? '#D4AF37'
                            : '#0F5132',
                      }}
                    />
                  </div>
                  <span className="text-[11px] font-medium text-muted whitespace-nowrap">
                    {d.label}
                  </span>
                </div>
              );
            })}
          </div>
        </div>

        {/* 30-day Contribution Heatmap */}
        <div className="lg:col-span-5 rounded-2xl bg-surface border border-hairline p-6 space-y-5 flex flex-col justify-between">
          <div className="space-y-1">
            <h2 className="text-base font-bold text-primary">{t.monthlyHeatmap}</h2>
            <p className="text-xs text-muted">
              {lang === 'ar' ? 'آخر 30 يوماً من الذكر والتسبيح' : 'Last 30 days of activity'}
            </p>
          </div>

          <div className="grid grid-cols-6 sm:grid-cols-10 gap-2">
            {last30Keys.map((key) => {
              const rec = state.dailyRecords[key];
              const score = (rec?.adhkarCompletedCount ?? 0) + Math.floor((rec?.tasbeehCount ?? 0) / 33);
              return (
                <div
                  key={key}
                  title={`${key}: ${rec?.adhkarCompletedCount ?? 0} ${t.adhkarLabel}, ${rec?.tasbeehCount ?? 0}`}
                  className={`aspect-square rounded-md transition-transform hover:scale-110 ${heatmapCellColor(score)}`}
                />
              );
            })}
          </div>

          <div className="flex items-center justify-end gap-2 text-[11px] text-muted">
            <span>{lang === 'ar' ? 'أقل' : 'Less'}</span>
            <span className="w-3 h-3 rounded-sm bg-black/[0.06] dark:bg-white/[0.08]" />
            <span className="w-3 h-3 rounded-sm bg-[#0F5132]/30 dark:bg-[#1E8A56]/35" />
            <span className="w-3 h-3 rounded-sm bg-[#0F5132]/60 dark:bg-[#1E8A56]/65" />
            <span className="w-3 h-3 rounded-sm bg-[#0F5132] dark:bg-[#22A06B]" />
            <span>{lang === 'ar' ? 'أكثر' : 'More'}</span>
          </div>
        </div>
      </section>

      {/* Most Completed Dhikr & Home Widget Preview */}
      <section className="grid grid-cols-1 lg:grid-cols-12 gap-6 items-stretch">
        <div className="lg:col-span-7 rounded-2xl bg-surface border border-hairline p-6 space-y-3 flex flex-col justify-center">
          <div className="flex items-center gap-2 text-xs font-semibold text-gold-brand">
            <Award className="w-4 h-4" />
            <span>{t.mostCompleted}</span>
          </div>

          {mostCompletedDhikr ? (
            <>
              <p className="font-arabic-body text-xl sm:text-2xl text-primary leading-relaxed line-clamp-3">
                {mostCompletedDhikr.item.arabicText}
              </p>
              <p className="text-xs text-muted tabular-nums">
                {mostCompletedDhikr.item.reference} ·{' '}
                {lang === 'ar'
                  ? `أُتمّ ${mostCompletedDhikr.count} مرة`
                  : `Completed ${mostCompletedDhikr.count} times`}
              </p>
            </>
          ) : (
            <p className="text-sm text-muted py-4">
              {lang === 'ar'
                ? 'ابدأ بإتمام أذكارك اليومية ليظهر هنا أكثر ذكر تواظب عليه.'
                : 'Complete your daily adhkar to highlight your most recited remembrance here.'}
            </p>
          )}
        </div>

        {/* Live Small Home Screen Widget Preview (Android + iOS) */}
        <div className="lg:col-span-5 rounded-2xl bg-surface border border-hairline p-6 space-y-4">
          <h2 className="text-sm font-bold text-primary">{t.widgetPreview}</h2>
          <div className="rounded-3xl p-5 bg-[#0F5132] text-[#FAF9F6] flex flex-col justify-between min-h-[146px] shadow-md max-w-[260px]">
            <div className="flex items-center justify-between gap-2">
              <span className="font-display font-bold text-base">أذكار المسلم</span>
              <span className="inline-flex items-center gap-1 text-xs font-bold tabular-nums text-[#E5C558]">
                <Flame className="w-3.5 h-3.5" />
                {state.streak.current}
              </span>
            </div>
            <div className="space-y-2">
              <p className="text-2xl font-bold tabular-nums leading-none">
                {todayCompletedCategoriesCount}/5{' '}
                <span className="text-xs font-normal opacity-80">{t.adhkarLabel}</span>
              </p>
              <div className="h-1.5 rounded-full bg-white/15 overflow-hidden">
                <div
                  className="h-full rounded-full bg-[#D4AF37]"
                  style={{ width: `${Math.min(100, (todayCompletedCategoriesCount / 5) * 100)}%` }}
                />
              </div>
            </div>
          </div>
        </div>
      </section>
    </div>
  );
};
