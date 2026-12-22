import React, { useMemo } from 'react';
import {
  ArrowLeft,
  ArrowRight,
  CheckCircle2,
  Flame,
  Share2,
  Star,
} from 'lucide-react';
import { APP_ASSETS } from '../../../../core/constants/assets';
import { STRINGS } from '../../../../core/constants/strings';
import type { CategoryId, Dhikr } from '../../../../core/types';
import { getDayPeriod, getHijriDateLabel } from '../../../../core/utils/dateUtils';
import { CategoryIcon } from '../../../../core/widgets/CategoryIcon';
import { useAppState } from '../../../../shared/context/AppStateContext';
import { ADHKAR_CATEGORIES, getAdhkarByCategory, getDailyFeaturedDhikr } from '../../data';

interface HomeScreenProps {
  onOpenCategory: (categoryId: CategoryId) => void;
  onOpenFavorites: () => void;
  onOpenAllCategories: () => void;
  onShareDhikr: (dhikr: Dhikr) => void;
}

export const HomeScreen: React.FC<HomeScreenProps> = ({
  onOpenCategory,
  onOpenFavorites,
  onOpenAllCategories,
  onShareDhikr,
}) => {
  const {
    state,
    todayKey,
    getCategoryProgressToday,
    toggleFavorite,
    todayCompletedCategoriesCount,
  } = useAppState();

  const lang = state.settings.language;
  const t = STRINGS[lang];
  const isRtl = lang === 'ar';
  const ArrowIcon = isRtl ? ArrowLeft : ArrowRight;

  const period = getDayPeriod();
  const greeting =
    period === 'morning'
      ? t.morningGreeting
      : period === 'afternoon'
      ? t.afternoonGreeting
      : period === 'evening'
      ? t.eveningGreeting
      : t.nightGreeting;

  const recommendedId: CategoryId =
    period === 'morning' || period === 'afternoon' ? 'morning' : 'evening';
  const recommendedCategory = ADHKAR_CATEGORIES.find((c) => c.id === recommendedId)!;
  const recommendedProgress = getCategoryProgressToday(recommendedId);

  const hijriDate = useMemo(() => getHijriDateLabel(lang), [lang]);
  const dailyDhikr = useMemo(() => getDailyFeaturedDhikr(todayKey), [todayKey]);
  const isDailyFav = state.favorites.includes(dailyDhikr.id);

  const featuredCategories = ADHKAR_CATEGORIES.slice(0, 8);

  return (
    <div className="space-y-8 animate-soft-enter">
      {/* Hero Banner with bespoke dawn mosque courtyard photography */}
      <section className="relative rounded-3xl overflow-hidden min-h-[240px] sm:min-h-[270px] flex items-end bg-[#0F5132]">
        <img
          src={APP_ASSETS.heroDawn}
          alt={lang === 'ar' ? 'فناء مسجد هادئ وقت الفجر' : 'Serene mosque courtyard at dawn'}
          referrerPolicy="no-referrer"
          className="absolute inset-0 w-full h-full object-cover"
        />
        <div
          className="absolute inset-0"
          style={{
            background: isRtl
              ? 'linear-gradient(to left, rgba(8, 36, 23, 0.90) 0%, rgba(15, 64, 41, 0.65) 55%, rgba(8, 36, 23, 0.35) 100%)'
              : 'linear-gradient(to right, rgba(8, 36, 23, 0.90) 0%, rgba(15, 64, 41, 0.65) 55%, rgba(8, 36, 23, 0.35) 100%)',
          }}
        />

        <div className="relative z-10 w-full p-6 sm:p-8 flex flex-col lg:flex-row lg:items-end justify-between gap-6">
          <div className="space-y-2 max-w-xl">
            <p className="text-xs sm:text-sm font-medium text-[#E5C558]">
              {hijriDate}
            </p>
            <h1 className="font-display text-3xl sm:text-4xl lg:text-[42px] font-bold text-[#FAF9F6] leading-tight">
              {greeting}
            </h1>
            <p className="text-sm text-[#FAF9F6]/80">
              {lang === 'ar'
                ? 'أذكار المسلم اليومية من حصن المسلم، محفوظة على جهازك بالكامل.'
                : 'Daily authentic Hisn Almuslim remembrances, stored offline on your device.'}
            </p>
          </div>

          {/* Primary Quick Action */}
          <div className="flex flex-wrap items-center gap-3 shrink-0">
            <button
              type="button"
              onClick={() => onOpenCategory(recommendedId)}
              className="min-h-[48px] px-6 inline-flex items-center gap-2.5 rounded-xl bg-[#D4AF37] hover:bg-[#C6A02D] text-[#0B2A1B] font-semibold text-sm transition-colors whitespace-nowrap"
            >
              <CategoryIcon name={recommendedCategory.icon} className="w-4 h-4" />
              <span>
                {lang === 'ar' ? recommendedCategory.nameAr : recommendedCategory.nameEn}
              </span>
              <span className="tabular-nums opacity-80 text-xs">
                {recommendedProgress.done}/{recommendedProgress.total}
              </span>
            </button>

            <button
              type="button"
              onClick={onOpenFavorites}
              className="min-h-[48px] px-4 inline-flex items-center gap-2 rounded-xl bg-white/12 hover:bg-white/20 text-[#FAF9F6] font-medium text-sm backdrop-blur-sm transition-colors whitespace-nowrap"
            >
              <Star className="w-4 h-4 text-[#E5C558]" />
              <span>{t.quickFavorites}</span>
              <span className="tabular-nums text-xs opacity-80">{state.favorites.length}</span>
            </button>
          </div>
        </div>
      </section>

      {/* Streak + Quick Progress Row (2-col balanced) */}
      <section className="grid grid-cols-1 md:grid-cols-3 gap-4">
        <div className="rounded-2xl bg-surface border border-hairline p-5 flex items-center justify-between gap-4">
          <div className="space-y-1">
            <p className="text-xs text-muted font-medium">{t.currentStreak}</p>
            <p className="text-3xl font-bold tabular-nums text-primary flex items-baseline gap-1.5">
              <span>{state.streak.current}</span>
              <span className="text-sm font-medium text-secondary">
                {state.streak.current === 1 ? t.day : t.days}
              </span>
            </p>
            <p className="text-xs text-muted tabular-nums">
              {t.bestStreak}: {state.streak.best} {t.days}
            </p>
          </div>
          <div className="w-12 h-12 rounded-2xl bg-gold-soft flex items-center justify-center shrink-0">
            <Flame className="w-6 h-6 text-gold-brand" />
          </div>
        </div>

        <button
          type="button"
          onClick={() => onOpenCategory('morning')}
          className="rounded-2xl bg-surface border border-hairline hover:border-subtle p-5 text-start flex items-center justify-between gap-4 transition-colors"
        >
          <div className="space-y-1.5">
            <p className="text-sm font-semibold text-primary">{t.quickMorning}</p>
            <p className="text-xs text-muted tabular-nums">
              {getCategoryProgressToday('morning').done} {t.of}{' '}
              {getCategoryProgressToday('morning').total} {t.adhkarLabel}
            </p>
          </div>
          {getCategoryProgressToday('morning').isComplete ? (
            <CheckCircle2 className="w-6 h-6 text-emerald-brand shrink-0" />
          ) : (
            <ArrowIcon className="w-5 h-5 text-muted shrink-0" />
          )}
        </button>

        <button
          type="button"
          onClick={() => onOpenCategory('evening')}
          className="rounded-2xl bg-surface border border-hairline hover:border-subtle p-5 text-start flex items-center justify-between gap-4 transition-colors"
        >
          <div className="space-y-1.5">
            <p className="text-sm font-semibold text-primary">{t.quickEvening}</p>
            <p className="text-xs text-muted tabular-nums">
              {getCategoryProgressToday('evening').done} {t.of}{' '}
              {getCategoryProgressToday('evening').total} {t.adhkarLabel}
            </p>
          </div>
          {getCategoryProgressToday('evening').isComplete ? (
            <CheckCircle2 className="w-6 h-6 text-emerald-brand shrink-0" />
          ) : (
            <ArrowIcon className="w-5 h-5 text-muted shrink-0" />
          )}
        </button>
      </section>

      {/* Daily Dhikr Card */}
      <section className="rounded-2xl bg-surface border border-hairline p-6 sm:p-7">
        <div className="flex items-center justify-between gap-4 mb-4">
          <div className="flex items-center gap-2 text-xs font-medium text-gold-brand">
            <span>{t.dailyDhikr}</span>
            <span aria-hidden="true" className="text-muted">·</span>
            <span className="text-muted">{t.sourceTag}</span>
          </div>
          <div className="flex items-center gap-1">
            <button
              type="button"
              onClick={() => toggleFavorite(dailyDhikr.id)}
              aria-label="Toggle favorite"
              className="min-h-[40px] min-w-[40px] flex items-center justify-center rounded-xl hover:bg-black/5 dark:hover:bg-white/10 transition-colors"
            >
              <Star
                className={`w-[18px] h-[18px] ${
                  isDailyFav ? 'fill-[#D4AF37] text-[#D4AF37]' : 'text-muted'
                }`}
              />
            </button>
            <button
              type="button"
              onClick={() => onShareDhikr(dailyDhikr)}
              aria-label={t.shareCard}
              className="min-h-[40px] min-w-[40px] flex items-center justify-center rounded-xl hover:bg-black/5 dark:hover:bg-white/10 transition-colors text-secondary"
            >
              <Share2 className="w-[18px] h-[18px]" />
            </button>
          </div>
        </div>

        <p className="font-display text-2xl sm:text-[27px] leading-[1.95] text-primary" dir="rtl">
          {dailyDhikr.arabicText}
        </p>

        <div className="mt-4 pt-4 border-t border-hairline flex flex-wrap items-center justify-between gap-3 text-xs text-muted">
          <span>{dailyDhikr.reference}</span>
          <button
            type="button"
            onClick={() => onOpenCategory(dailyDhikr.categoryId)}
            className="text-emerald-brand font-semibold hover:underline inline-flex items-center gap-1 whitespace-nowrap"
          >
            <span>{t.continueReading}</span>
            <ArrowIcon className="w-3.5 h-3.5" />
          </button>
        </div>
      </section>

      {/* Categories Grid */}
      <section className="space-y-4">
        <div className="flex items-center justify-between gap-4">
          <h2 className="font-display text-2xl font-bold text-primary">
            {t.categoriesTitle}
          </h2>
          <button
            type="button"
            onClick={onOpenAllCategories}
            className="text-sm font-semibold text-emerald-brand hover:underline inline-flex items-center gap-1 whitespace-nowrap min-h-[44px]"
          >
            <span>{t.viewAll}</span>
            <span className="tabular-nums text-xs opacity-75">({ADHKAR_CATEGORIES.length})</span>
            <ArrowIcon className="w-4 h-4" />
          </button>
        </div>

        <div className="grid grid-cols-2 sm:grid-cols-3 lg:grid-cols-4 gap-3 sm:gap-4">
          {featuredCategories.map((cat) => {
            const count = getAdhkarByCategory(cat.id).length;
            const prog = getCategoryProgressToday(cat.id);
            return (
              <button
                key={cat.id}
                type="button"
                onClick={() => onOpenCategory(cat.id)}
                className="group rounded-2xl bg-surface border border-hairline hover:border-subtle p-4 sm:p-5 text-start transition-all duration-200 flex flex-col justify-between gap-4 min-h-[126px]"
              >
                <div className="flex items-start justify-between gap-2">
                  <div
                    className="w-10 h-10 rounded-xl flex items-center justify-center shrink-0 transition-transform duration-200 group-hover:scale-105"
                    style={{
                      backgroundColor: `${cat.accentColor}18`,
                      color: cat.accentColor,
                    }}
                  >
                    <CategoryIcon name={cat.icon} className="w-5 h-5" />
                  </div>
                  {prog.isComplete && (
                    <CheckCircle2 className="w-4 h-4 text-emerald-brand shrink-0 mt-1" />
                  )}
                </div>

                <div className="space-y-1">
                  <h3 className="font-semibold text-sm sm:text-[15px] text-primary leading-snug">
                    {lang === 'ar' ? cat.nameAr : cat.nameEn}
                  </h3>
                  <p className="text-xs text-muted tabular-nums">
                    {prog.done > 0 ? `${prog.done}/${count}` : `${count} ${t.adhkarLabel}`}
                  </p>
                </div>
              </button>
            );
          })}
        </div>
      </section>

      {/* Quiet today summary strip (compact widget preview anchor) */}
      <section className="rounded-2xl bg-surface-subtle p-5 flex flex-col sm:flex-row sm:items-center justify-between gap-4">
        <div className="space-y-0.5">
          <p className="text-sm font-semibold text-primary">
            {lang === 'ar' ? 'إنجاز اليوم' : "Today's Progress"}
          </p>
          <p className="text-xs text-muted tabular-nums">
            {lang === 'ar'
              ? `أتممت ${todayCompletedCategoriesCount} من 5 أقسام يومية مقترحة · إجمالي التسبيحات: ${state.totalTasbeehCount}`
              : `${todayCompletedCategoriesCount} of 5 daily categories completed · Total tasbeeh: ${state.totalTasbeehCount}`}
          </p>
        </div>
        <div className="h-2 w-full sm:w-48 rounded-full bg-black/8 dark:bg-white/10 overflow-hidden shrink-0">
          <div
            className="h-full rounded-full bg-emerald-brand transition-all duration-300"
            style={{ width: `${Math.min(100, (todayCompletedCategoriesCount / 5) * 100)}%` }}
          />
        </div>
      </section>
    </div>
  );
};
