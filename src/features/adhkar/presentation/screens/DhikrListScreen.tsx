import React from 'react';
import { ArrowLeft, ArrowRight, CheckCircle2 } from 'lucide-react';
import { STRINGS } from '../../../../core/constants/strings';
import type { CategoryId, Dhikr } from '../../../../core/types';
import { CategoryIcon } from '../../../../core/widgets/CategoryIcon';
import { useAppState } from '../../../../shared/context/AppStateContext';
import { getAdhkarByCategory, getCategoryById } from '../../data';
import { DhikrCard } from '../components/DhikrCard';

interface DhikrListScreenProps {
  categoryId: CategoryId;
  onBack: () => void;
  onShareDhikr: (dhikr: Dhikr) => void;
}

export const DhikrListScreen: React.FC<DhikrListScreenProps> = ({
  categoryId,
  onBack,
  onShareDhikr,
}) => {
  const { state, getCategoryProgressToday } = useAppState();
  const lang = state.settings.language;
  const t = STRINGS[lang];
  const BackIcon = lang === 'ar' ? ArrowRight : ArrowLeft;

  const category = getCategoryById(categoryId);
  const items = getAdhkarByCategory(categoryId);
  const progress = getCategoryProgressToday(categoryId);
  const pct = progress.total > 0 ? Math.round((progress.done / progress.total) * 100) : 0;

  if (!category) return null;

  return (
    <div className="space-y-6 animate-soft-enter">
      {/* Header */}
      <div className="space-y-4">
        <button
          type="button"
          onClick={onBack}
          className="min-h-[44px] inline-flex items-center gap-2 text-sm font-medium text-secondary hover:text-primary transition-colors"
        >
          <BackIcon className="w-4 h-4" />
          <span>{t.back}</span>
        </button>

        <div className="rounded-2xl bg-surface border border-hairline p-5 sm:p-6 flex flex-col sm:flex-row sm:items-center justify-between gap-4">
          <div className="flex items-start gap-4">
            <div
              className="w-12 h-12 rounded-2xl flex items-center justify-center shrink-0"
              style={{
                backgroundColor: `${category.accentColor}18`,
                color: category.accentColor,
              }}
            >
              <CategoryIcon name={category.icon} className="w-6 h-6" />
            </div>
            <div className="space-y-1">
              <h1 className="font-display text-2xl sm:text-3xl font-bold text-primary">
                {lang === 'ar' ? category.nameAr : category.nameEn}
              </h1>
              <p className="text-xs sm:text-sm text-muted">
                {lang === 'ar' ? category.descriptionAr : category.descriptionEn}
              </p>
            </div>
          </div>

          <div className="flex items-center gap-3 sm:flex-col sm:items-end shrink-0">
            <div className="text-sm font-bold tabular-nums flex items-center gap-1.5 text-primary">
              {progress.isComplete && <CheckCircle2 className="w-4 h-4 text-emerald-brand" />}
              <span>
                {progress.done} / {progress.total}
              </span>
            </div>
            <div className="w-28 h-1.5 rounded-full bg-black/6 dark:bg-white/10 overflow-hidden">
              <div
                className="h-full rounded-full transition-all duration-300"
                style={{
                  width: `${pct}%`,
                  backgroundColor: progress.isComplete ? '#0F5132' : category.accentColor,
                }}
              />
            </div>
          </div>
        </div>
      </div>

      {/* List of Adhkar Cards */}
      <div className="space-y-4">
        {items.map((item, idx) => (
          <DhikrCard
            key={item.id}
            dhikr={item}
            index={idx}
            onShare={onShareDhikr}
          />
        ))}
      </div>
    </div>
  );
};
