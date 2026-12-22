import React, { useMemo, useState } from 'react';
import { CheckCircle2, Clock, Search, Star, X } from 'lucide-react';
import { STRINGS } from '../../../../core/constants/strings';
import type { CategoryId, Dhikr } from '../../../../core/types';
import { matchesSearch } from '../../../../core/utils/arabicSearch';
import { CategoryIcon } from '../../../../core/widgets/CategoryIcon';
import { useAppState } from '../../../../shared/context/AppStateContext';
import { ADHKAR_CATEGORIES, ALL_ADHKAR, getAdhkarByCategory } from '../../data';
import { DhikrCard } from '../components/DhikrCard';

interface CategoriesScreenProps {
  initialFilter?: 'all' | 'favorites';
  onOpenCategory: (categoryId: CategoryId) => void;
  onShareDhikr: (dhikr: Dhikr) => void;
}

export const CategoriesScreen: React.FC<CategoriesScreenProps> = ({
  initialFilter = 'all',
  onOpenCategory,
  onShareDhikr,
}) => {
  const {
    state,
    getCategoryProgressToday,
    addRecentSearch,
    clearRecentSearches,
  } = useAppState();

  const lang = state.settings.language;
  const t = STRINGS[lang];
  const [filter, setFilter] = useState<'all' | 'favorites'>(initialFilter);
  const [query, setQuery] = useState('');

  const trimmedQuery = query.trim();

  const searchResults = useMemo(() => {
    if (!trimmedQuery) return [];
    return ALL_ADHKAR.filter((item) => {
      const cat = ADHKAR_CATEGORIES.find((c) => c.id === item.categoryId);
      return matchesSearch(
        trimmedQuery,
        item.arabicText,
        item.reference,
        item.translation,
        cat?.nameAr,
        cat?.nameEn
      );
    });
  }, [trimmedQuery]);

  const favoriteItems = useMemo(() => {
    return state.favorites
      .map((id) => ALL_ADHKAR.find((item) => item.id === id))
      .filter((item): item is Dhikr => Boolean(item));
  }, [state.favorites]);

  const handleSearchSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    if (trimmedQuery) {
      addRecentSearch(trimmedQuery);
    }
  };

  return (
    <div className="space-y-6 animate-soft-enter">
      {/* Header + Segmented control */}
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
        <div>
          <h1 className="font-display text-3xl font-bold text-primary">
            {filter === 'favorites' ? t.quickFavorites : t.categoriesTitle}
          </h1>
          <p className="text-xs text-muted mt-1 tabular-nums">
            {ALL_ADHKAR.length} {t.adhkarLabel} · {ADHKAR_CATEGORIES.length}{' '}
            {lang === 'ar' ? 'قسماً من حصن المسلم' : 'categories from Hisn Almuslim'}
          </p>
        </div>

        <div className="inline-flex items-center gap-1 p-1 rounded-xl bg-surface-subtle self-start">
          <button
            type="button"
            onClick={() => setFilter('all')}
            className={`min-h-[40px] px-4 text-xs font-semibold rounded-lg transition-colors whitespace-nowrap ${
              filter === 'all'
                ? 'bg-surface text-primary shadow-sm'
                : 'text-secondary hover:text-primary'
            }`}
          >
            {lang === 'ar' ? 'جميع الأقسام' : 'All Categories'}
          </button>
          <button
            type="button"
            onClick={() => setFilter('favorites')}
            className={`min-h-[40px] px-4 text-xs font-semibold rounded-lg transition-colors inline-flex items-center gap-1.5 whitespace-nowrap ${
              filter === 'favorites'
                ? 'bg-surface text-primary shadow-sm'
                : 'text-secondary hover:text-primary'
            }`}
          >
            <Star className="w-3.5 h-3.5 text-gold-brand" />
            <span>{t.quickFavorites}</span>
            <span className="tabular-nums opacity-70">{favoriteItems.length}</span>
          </button>
        </div>
      </div>

      {/* Instant diacritic-insensitive search bar */}
      <form onSubmit={handleSearchSubmit} className="relative">
        <Search className="w-4 h-4 text-muted absolute start-4 top-1/2 -translate-y-1/2 pointer-events-none" />
        <input
          type="text"
          value={query}
          onChange={(e) => setQuery(e.target.value)}
          placeholder={t.searchPlaceholder}
          className="w-full min-h-[48px] ps-11 pe-11 rounded-2xl bg-surface border border-hairline focus:border-emerald-700/50 focus:outline-none text-sm text-primary placeholder:text-muted transition-colors"
        />
        {query && (
          <button
            type="button"
            onClick={() => setQuery('')}
            aria-label="Clear search"
            className="min-h-[40px] min-w-[40px] flex items-center justify-center rounded-xl absolute end-1 top-1/2 -translate-y-1/2 text-muted hover:text-primary"
          >
            <X className="w-4 h-4" />
          </button>
        )}
      </form>

      {/* Recent searches when input empty */}
      {!trimmedQuery && state.recentSearches.length > 0 && filter === 'all' && (
        <div className="flex flex-wrap items-center gap-2">
          <span className="text-xs text-muted inline-flex items-center gap-1 me-1">
            <Clock className="w-3.5 h-3.5" />
            {t.recentSearches}:
          </span>
          {state.recentSearches.map((term) => (
            <button
              key={term}
              type="button"
              onClick={() => setQuery(term)}
              className="px-3 py-1.5 text-xs font-medium text-secondary bg-surface-subtle hover:text-primary rounded-lg transition-colors whitespace-nowrap"
            >
              {term}
            </button>
          ))}
          <button
            type="button"
            onClick={clearRecentSearches}
            className="text-xs text-muted hover:text-primary ms-1 underline"
          >
            {t.clearHistory}
          </button>
        </div>
      )}

      {/* Search Results View */}
      {trimmedQuery ? (
        <div className="space-y-4">
          <p className="text-xs text-muted tabular-nums">
            {lang === 'ar'
              ? `تم العثور على ${searchResults.length} نتيجة`
              : `${searchResults.length} results found`}
          </p>
          {searchResults.length === 0 ? (
            <div className="rounded-2xl bg-surface border border-hairline p-10 text-center space-y-2">
              <Search className="w-8 h-8 text-muted mx-auto opacity-50" />
              <p className="text-sm font-semibold text-primary">{t.noResults}</p>
            </div>
          ) : (
            <div className="grid grid-cols-1 gap-4">
              {searchResults.map((item) => (
                <DhikrCard
                  key={item.id}
                  dhikr={item}
                  showCategoryLabel
                  onShare={onShareDhikr}
                />
              ))}
            </div>
          )}
        </div>
      ) : filter === 'favorites' ? (
        /* Favorites View */
        favoriteItems.length === 0 ? (
          <div className="rounded-2xl bg-surface border border-hairline p-12 text-center space-y-3">
            <Star className="w-9 h-9 text-gold-brand mx-auto opacity-60" />
            <p className="text-base font-semibold text-primary">{t.noFavorites}</p>
            <p className="text-xs text-muted max-w-sm mx-auto">{t.noFavoritesHint}</p>
          </div>
        ) : (
          <div className="grid grid-cols-1 gap-4">
            {favoriteItems.map((item, idx) => (
              <DhikrCard
                key={item.id}
                dhikr={item}
                index={idx}
                showCategoryLabel
                onShare={onShareDhikr}
              />
            ))}
          </div>
        )
      ) : (
        /* All 14 Categories Grid */
        <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-4">
          {ADHKAR_CATEGORIES.map((cat) => {
            const count = getAdhkarByCategory(cat.id).length;
            const prog = getCategoryProgressToday(cat.id);
            const pct = count > 0 ? Math.round((prog.done / count) * 100) : 0;

            return (
              <button
                key={cat.id}
                type="button"
                onClick={() => onOpenCategory(cat.id)}
                className="group rounded-2xl bg-surface border border-hairline hover:border-subtle p-5 text-start transition-colors flex flex-col justify-between gap-4"
              >
                <div className="flex items-start justify-between gap-3">
                  <div
                    className="w-11 h-11 rounded-xl flex items-center justify-center shrink-0 transition-transform duration-200 group-hover:scale-105"
                    style={{
                      backgroundColor: `${cat.accentColor}18`,
                      color: cat.accentColor,
                    }}
                  >
                    <CategoryIcon name={cat.icon} className="w-5 h-5" />
                  </div>
                  <div className="text-xs text-muted tabular-nums flex items-center gap-1.5">
                    <span>
                      {prog.done}/{count}
                    </span>
                    {prog.isComplete && <CheckCircle2 className="w-4 h-4 text-emerald-brand" />}
                  </div>
                </div>

                <div className="space-y-1">
                  <h2 className="text-base font-bold text-primary">
                    {lang === 'ar' ? cat.nameAr : cat.nameEn}
                  </h2>
                  <p className="text-xs text-muted leading-relaxed line-clamp-2">
                    {lang === 'ar' ? cat.descriptionAr : cat.descriptionEn}
                  </p>
                </div>

                <div className="h-1 w-full rounded-full bg-black/6 dark:bg-white/10 overflow-hidden">
                  <div
                    className="h-full rounded-full transition-all duration-300"
                    style={{
                      width: `${pct}%`,
                      backgroundColor: prog.isComplete ? '#0F5132' : cat.accentColor,
                    }}
                  />
                </div>
              </button>
            );
          })}
        </div>
      )}
    </div>
  );
};
