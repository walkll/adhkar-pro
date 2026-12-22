import React, { createContext, useCallback, useContext, useEffect, useMemo, useState } from 'react';
import { MILESTONE_DAYS, STORAGE_KEY } from '../../core/constants/assets';
import type {
  AppSettings,
  AppState,
  CategoryId,
  DailyRecord,
  FontSizePreset,
  LanguageCode,
  NotificationSettings,
  TasbeehSession,
  ThemeMode,
} from '../../core/types';
import { getOffsetDateKey, getTodayKey } from '../../core/utils/dateUtils';
import { playCompletionChime, playSoftClick, triggerHaptic } from '../../core/utils/audioHaptics';
import { getAdhkarByCategory, getDhikrById, TASBEEH_PRESETS } from '../../features/adhkar/data';

const DEFAULT_NOTIFICATIONS: NotificationSettings = {
  enabled: true,
  morningTime: '06:30',
  eveningTime: '17:30',
  sleepTime: '22:00',
  categoryReminders: {},
  permissionGranted: false,
  snoozedUntil: null,
};

const DEFAULT_SETTINGS: AppSettings = {
  theme: 'light',
  fontSize: 'medium',
  language: 'ar',
  showTranslation: false,
  showTransliteration: false,
  hapticsEnabled: true,
  soundEnabled: true,
  playbackSpeed: 1,
  notifications: DEFAULT_NOTIFICATIONS,
};

function createInitialState(): AppState {
  return {
    dailyProgress: {},
    dailyRecords: {},
    favorites: ['m1', 'm7', 'd1'],
    recentSearches: ['آية الكرسي', 'الاستغفار'],
    tasbeehSessions: [],
    totalTasbeehCount: 0,
    activeTasbeehCount: 0,
    activeTasbeehPresetId: TASBEEH_PRESETS[0].id,
    activeTasbeehTarget: 33,
    streak: {
      current: 0,
      best: 0,
      lastCompletedDate: null,
      celebratedMilestones: [],
    },
    dhikrCompletionCounts: {},
    settings: DEFAULT_SETTINGS,
    hasSeenOnboarding: true,
  };
}

function loadState(): AppState {
  try {
    const raw = localStorage.getItem(STORAGE_KEY);
    if (!raw) return createInitialState();
    const parsed = JSON.parse(raw) as Partial<AppState>;
    return {
      ...createInitialState(),
      ...parsed,
      streak: {
        ...createInitialState().streak,
        ...(parsed.streak ?? {}),
      },
      settings: {
        ...DEFAULT_SETTINGS,
        ...(parsed.settings ?? {}),
        notifications: {
          ...DEFAULT_NOTIFICATIONS,
          ...(parsed.settings?.notifications ?? {}),
        },
      },
    };
  } catch {
    return createInitialState();
  }
}

interface AppContextValue {
  state: AppState;
  todayKey: string;
  activeMilestone: number | null;
  dismissMilestone: () => void;
  activeReminder: { title: string; categoryId: CategoryId } | null;
  dismissReminder: () => void;
  snoozeReminder: () => void;
  triggerPreviewReminder: (categoryId?: CategoryId) => void;
  getDhikrCountToday: (dhikrId: string) => number;
  getCategoryProgressToday: (categoryId: CategoryId) => { done: number; total: number; isComplete: boolean };
  incrementDhikr: (dhikrId: string) => void;
  resetDhikr: (dhikrId: string) => void;
  toggleFavorite: (dhikrId: string) => void;
  addRecentSearch: (query: string) => void;
  clearRecentSearches: () => void;
  incrementTasbeeh: () => boolean;
  setTasbeehPreset: (presetId: string) => void;
  setTasbeehTarget: (target: number) => void;
  resetTasbeeh: (saveSession: boolean, durationSeconds?: number) => void;
  updateSettings: (partial: Partial<AppSettings>) => void;
  updateNotifications: (partial: Partial<NotificationSettings>) => void;
  setTheme: (theme: ThemeMode) => void;
  setFontSize: (fontSize: FontSizePreset) => void;
  setLanguage: (language: LanguageCode) => void;
  resetAllData: () => void;
  todayCompletedCategoriesCount: number;
}

const AppStateContext = createContext<AppContextValue | null>(null);

export const AppStateProvider: React.FC<{ children: React.ReactNode }> = ({ children }) => {
  const [state, setState] = useState<AppState>(() => loadState());
  const [activeMilestone, setActiveMilestone] = useState<number | null>(null);
  const [activeReminder, setActiveReminder] = useState<{ title: string; categoryId: CategoryId } | null>(null);

  const todayKey = useMemo(() => getTodayKey(), []);

  // Persist to localStorage
  useEffect(() => {
    try {
      localStorage.setItem(STORAGE_KEY, JSON.stringify(state));
    } catch {
      // Ignore quota errors
    }
  }, [state]);

  // Apply Light / Dark / AMOLED / System theme
  useEffect(() => {
    const root = document.documentElement;
    const apply = () => {
      const mode = state.settings.theme;
      const prefersDark = window.matchMedia && window.matchMedia('(prefers-color-scheme: dark)').matches;
      const isDark = mode === 'dark' || mode === 'amoled' || (mode === 'system' && prefersDark);
      root.classList.toggle('dark', isDark);
      root.classList.toggle('amoled', mode === 'amoled');
      const metaTheme = document.querySelector('meta[name="theme-color"]');
      if (metaTheme) {
        metaTheme.setAttribute('content', mode === 'amoled' ? '#0B0B0B' : isDark ? '#101513' : '#0F5132');
      }
    };
    apply();
    if (state.settings.theme === 'system' && window.matchMedia) {
      const mq = window.matchMedia('(prefers-color-scheme: dark)');
      mq.addEventListener('change', apply);
      return () => mq.removeEventListener('change', apply);
    }
  }, [state.settings.theme]);

  // Apply RTL/LTR direction & language attribute
  useEffect(() => {
    const root = document.documentElement;
    const lang = state.settings.language;
    root.setAttribute('lang', lang);
    root.setAttribute('dir', lang === 'ar' ? 'rtl' : 'ltr');
  }, [state.settings.language]);

  // Check if streak was broken after missing a day (on mount)
  useEffect(() => {
    setState((prev) => {
      const { lastCompletedDate, current } = prev.streak;
      if (!lastCompletedDate || current === 0) return prev;
      const yesterday = getOffsetDateKey(-1);
      if (lastCompletedDate !== todayKey && lastCompletedDate !== yesterday) {
        return {
          ...prev,
          streak: {
            ...prev.streak,
            current: 0,
          },
        };
      }
      return prev;
    });
  }, [todayKey]);

  // Periodic notification check while app is open
  useEffect(() => {
    if (!state.settings.notifications.enabled) return;
    const check = () => {
      const now = new Date();
      const hh = String(now.getHours()).padStart(2, '0');
      const mm = String(now.getMinutes()).padStart(2, '0');
      const current = `${hh}:${mm}`;
      const snoozedUntil = state.settings.notifications.snoozedUntil;
      if (snoozedUntil && new Date(snoozedUntil).getTime() > now.getTime()) return;

      const { morningTime, eveningTime, sleepTime } = state.settings.notifications;
      const match =
        current === morningTime
          ? { title: state.settings.language === 'ar' ? 'حان وقت أذكار الصباح' : 'Time for Morning Adhkar', categoryId: 'morning' as CategoryId }
          : current === eveningTime
          ? { title: state.settings.language === 'ar' ? 'حان وقت أذكار المساء' : 'Time for Evening Adhkar', categoryId: 'evening' as CategoryId }
          : current === sleepTime
          ? { title: state.settings.language === 'ar' ? 'لا تنسَ أذكار النوم' : 'Time for Sleep Adhkar', categoryId: 'sleep' as CategoryId }
          : null;

      if (match) {
        setActiveReminder(match);
        if (typeof Notification !== 'undefined' && Notification.permission === 'granted') {
          try {
            new Notification('Adhkar Pro', { body: match.title });
          } catch {
            // Ignore in sandboxed iframe
          }
        }
      }
    };
    const timer = window.setInterval(check, 60000);
    return () => window.clearInterval(timer);
  }, [state.settings.notifications, state.settings.language]);

  const getDhikrCountToday = useCallback(
    (dhikrId: string): number => state.dailyProgress[todayKey]?.[dhikrId] ?? 0,
    [state.dailyProgress, todayKey]
  );

  const getCategoryProgressToday = useCallback(
    (categoryId: CategoryId) => {
      const items = getAdhkarByCategory(categoryId);
      const dayMap = state.dailyProgress[todayKey] ?? {};
      const done = items.filter((item) => (dayMap[item.id] ?? 0) >= item.repetition).length;
      const total = items.length;
      return { done, total, isComplete: total > 0 && done >= total };
    },
    [state.dailyProgress, todayKey]
  );

  const incrementDhikr = useCallback(
    (dhikrId: string) => {
      const dhikr = getDhikrById(dhikrId);
      if (!dhikr) return;

      let shouldChime = false;
      let reachedMilestone: number | null = null;

      setState((prev) => {
        const dayProgress = { ...(prev.dailyProgress[todayKey] ?? {}) };
        const currentCount = dayProgress[dhikrId] ?? 0;
        if (currentCount >= dhikr.repetition) {
          return prev;
        }
        const nextCount = currentCount + 1;
        dayProgress[dhikrId] = nextCount;
        const justFinishedDhikr = nextCount >= dhikr.repetition;
        if (justFinishedDhikr) {
          shouldChime = true;
        }

        const existingRecord: DailyRecord = prev.dailyRecords[todayKey] ?? {
          date: todayKey,
          completedDhikrIds: [],
          completedCategoryIds: [],
          tasbeehCount: 0,
          adhkarCompletedCount: 0,
          minutesSpent: 0,
        };

        const completedDhikrIds = justFinishedDhikr
          ? Array.from(new Set([...existingRecord.completedDhikrIds, dhikrId]))
          : existingRecord.completedDhikrIds;

        const categoryItems = getAdhkarByCategory(dhikr.categoryId);
        const categoryComplete =
          categoryItems.length > 0 &&
          categoryItems.every((item) => (dayProgress[item.id] ?? 0) >= item.repetition);

        const completedCategoryIds = categoryComplete
          ? Array.from(new Set([...existingRecord.completedCategoryIds, dhikr.categoryId]))
          : existingRecord.completedCategoryIds;

        const updatedRecord: DailyRecord = {
          ...existingRecord,
          completedDhikrIds,
          completedCategoryIds,
          adhkarCompletedCount: completedDhikrIds.length,
          minutesSpent: Number((existingRecord.minutesSpent + 0.15).toFixed(2)),
        };

        let nextStreak = prev.streak;
        if (categoryComplete && prev.streak.lastCompletedDate !== todayKey) {
          const yesterday = getOffsetDateKey(-1);
          const nextCurrent =
            prev.streak.lastCompletedDate === yesterday ? prev.streak.current + 1 : 1;
          const nextBest = Math.max(prev.streak.best, nextCurrent);
          const newlyHit = MILESTONE_DAYS.find(
            (m) => nextCurrent >= m && !prev.streak.celebratedMilestones.includes(m)
          );
          if (newlyHit) {
            reachedMilestone = newlyHit;
          }
          nextStreak = {
            current: nextCurrent,
            best: nextBest,
            lastCompletedDate: todayKey,
            celebratedMilestones: newlyHit
              ? [...prev.streak.celebratedMilestones, newlyHit]
              : prev.streak.celebratedMilestones,
          };
        }

        const nextCompletionCounts = justFinishedDhikr
          ? {
              ...prev.dhikrCompletionCounts,
              [dhikrId]: (prev.dhikrCompletionCounts[dhikrId] ?? 0) + 1,
            }
          : prev.dhikrCompletionCounts;

        return {
          ...prev,
          dailyProgress: {
            ...prev.dailyProgress,
            [todayKey]: dayProgress,
          },
          dailyRecords: {
            ...prev.dailyRecords,
            [todayKey]: updatedRecord,
          },
          streak: nextStreak,
          dhikrCompletionCounts: nextCompletionCounts,
        };
      });

      if (shouldChime) {
        triggerHaptic([24, 40, 24], state.settings.hapticsEnabled);
        playCompletionChime(state.settings.soundEnabled);
      } else {
        triggerHaptic(12, state.settings.hapticsEnabled);
        playSoftClick(state.settings.soundEnabled);
      }

      if (reachedMilestone !== null) {
        setActiveMilestone(reachedMilestone);
      }
    },
    [todayKey, state.settings.hapticsEnabled, state.settings.soundEnabled]
  );

  const resetDhikr = useCallback(
    (dhikrId: string) => {
      setState((prev) => {
        const dayProgress = { ...(prev.dailyProgress[todayKey] ?? {}) };
        delete dayProgress[dhikrId];
        return {
          ...prev,
          dailyProgress: {
            ...prev.dailyProgress,
            [todayKey]: dayProgress,
          },
        };
      });
      triggerHaptic(18, state.settings.hapticsEnabled);
    },
    [todayKey, state.settings.hapticsEnabled]
  );

  const toggleFavorite = useCallback((dhikrId: string) => {
    setState((prev) => {
      const exists = prev.favorites.includes(dhikrId);
      return {
        ...prev,
        favorites: exists
          ? prev.favorites.filter((id) => id !== dhikrId)
          : [dhikrId, ...prev.favorites],
      };
    });
  }, []);

  const addRecentSearch = useCallback((query: string) => {
    const trimmed = query.trim();
    if (!trimmed) return;
    setState((prev) => ({
      ...prev,
      recentSearches: [trimmed, ...prev.recentSearches.filter((q) => q !== trimmed)].slice(0, 6),
    }));
  }, []);

  const clearRecentSearches = useCallback(() => {
    setState((prev) => ({ ...prev, recentSearches: [] }));
  }, []);

  const incrementTasbeeh = useCallback((): boolean => {
    let hitTarget = false;
    setState((prev) => {
      const nextActive = prev.activeTasbeehCount + 1;
      if (prev.activeTasbeehTarget > 0 && nextActive === prev.activeTasbeehTarget) {
        hitTarget = true;
      }
      const existingRecord: DailyRecord = prev.dailyRecords[todayKey] ?? {
        date: todayKey,
        completedDhikrIds: [],
        completedCategoryIds: [],
        tasbeehCount: 0,
        adhkarCompletedCount: 0,
        minutesSpent: 0,
      };
      return {
        ...prev,
        activeTasbeehCount: nextActive,
        totalTasbeehCount: prev.totalTasbeehCount + 1,
        dailyRecords: {
          ...prev.dailyRecords,
          [todayKey]: {
            ...existingRecord,
            tasbeehCount: existingRecord.tasbeehCount + 1,
            minutesSpent: Number((existingRecord.minutesSpent + 0.04).toFixed(2)),
          },
        },
      };
    });

    if (hitTarget) {
      triggerHaptic([45, 60, 45], state.settings.hapticsEnabled);
      playCompletionChime(state.settings.soundEnabled);
    } else {
      triggerHaptic(14, state.settings.hapticsEnabled);
      playSoftClick(state.settings.soundEnabled);
    }
    return hitTarget;
  }, [todayKey, state.settings.hapticsEnabled, state.settings.soundEnabled]);

  const setTasbeehPreset = useCallback((presetId: string) => {
    const preset = TASBEEH_PRESETS.find((p) => p.id === presetId);
    if (!preset) return;
    setState((prev) => ({
      ...prev,
      activeTasbeehPresetId: presetId,
      activeTasbeehTarget: preset.defaultTarget,
      activeTasbeehCount: 0,
    }));
  }, []);

  const setTasbeehTarget = useCallback((target: number) => {
    const safe = Math.max(1, Math.min(9999, Math.floor(target)));
    setState((prev) => ({ ...prev, activeTasbeehTarget: safe }));
  }, []);

  const resetTasbeeh = useCallback((saveSession: boolean, durationSeconds = 0) => {
    setState((prev) => {
      const preset = TASBEEH_PRESETS.find((p) => p.id === prev.activeTasbeehPresetId) ?? TASBEEH_PRESETS[0];
      let nextSessions = prev.tasbeehSessions;
      if (saveSession && prev.activeTasbeehCount > 0) {
        const session: TasbeehSession = {
          id: `${Date.now()}`,
          presetId: preset.id,
          text: preset.arabicText,
          count: prev.activeTasbeehCount,
          target: prev.activeTasbeehTarget,
          completedAt: new Date().toISOString(),
          durationSeconds,
        };
        nextSessions = [session, ...prev.tasbeehSessions].slice(0, 30);
      }
      return {
        ...prev,
        activeTasbeehCount: 0,
        tasbeehSessions: nextSessions,
      };
    });
  }, []);

  const updateSettings = useCallback((partial: Partial<AppSettings>) => {
    setState((prev) => ({
      ...prev,
      settings: {
        ...prev.settings,
        ...partial,
      },
    }));
  }, []);

  const updateNotifications = useCallback((partial: Partial<NotificationSettings>) => {
    setState((prev) => ({
      ...prev,
      settings: {
        ...prev.settings,
        notifications: {
          ...prev.settings.notifications,
          ...partial,
        },
      },
    }));
  }, []);

  const setTheme = useCallback((theme: ThemeMode) => updateSettings({ theme }), [updateSettings]);
  const setFontSize = useCallback((fontSize: FontSizePreset) => updateSettings({ fontSize }), [updateSettings]);
  const setLanguage = useCallback((language: LanguageCode) => updateSettings({ language }), [updateSettings]);

  const resetAllData = useCallback(() => {
    try {
      localStorage.removeItem(STORAGE_KEY);
    } catch {
      // Ignore
    }
    setState(createInitialState());
  }, []);

  const triggerPreviewReminder = useCallback(
    (categoryId: CategoryId = 'morning') => {
      const title =
        categoryId === 'evening'
          ? state.settings.language === 'ar'
            ? 'حان وقت أذكار المساء'
            : 'Time for Evening Adhkar'
          : categoryId === 'sleep'
          ? state.settings.language === 'ar'
            ? 'لا تنسَ أذكار النوم'
            : 'Time for Sleep Adhkar'
          : state.settings.language === 'ar'
          ? 'حان وقت أذكار الصباح'
          : 'Time for Morning Adhkar';
      setActiveReminder({ title, categoryId });
    },
    [state.settings.language]
  );

  const snoozeReminder = useCallback(() => {
    const snoozeDate = new Date(Date.now() + 10 * 60 * 1000).toISOString();
    updateNotifications({ snoozedUntil: snoozeDate });
    setActiveReminder(null);
  }, [updateNotifications]);

  const todayCompletedCategoriesCount = useMemo(
    () => state.dailyRecords[todayKey]?.completedCategoryIds.length ?? 0,
    [state.dailyRecords, todayKey]
  );

  const value: AppContextValue = {
    state,
    todayKey,
    activeMilestone,
    dismissMilestone: () => setActiveMilestone(null),
    activeReminder,
    dismissReminder: () => setActiveReminder(null),
    snoozeReminder,
    triggerPreviewReminder,
    getDhikrCountToday,
    getCategoryProgressToday,
    incrementDhikr,
    resetDhikr,
    toggleFavorite,
    addRecentSearch,
    clearRecentSearches,
    incrementTasbeeh,
    setTasbeehPreset,
    setTasbeehTarget,
    resetTasbeeh,
    updateSettings,
    updateNotifications,
    setTheme,
    setFontSize,
    setLanguage,
    resetAllData,
    todayCompletedCategoriesCount,
  };

  return <AppStateContext.Provider value={value}>{children}</AppStateContext.Provider>;
};

export function useAppState(): AppContextValue {
  const ctx = useContext(AppStateContext);
  if (!ctx) {
    throw new Error('useAppState must be used inside AppStateProvider');
  }
  return ctx;
}
