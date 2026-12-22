export type ThemeMode = 'light' | 'dark' | 'amoled' | 'system';

export type FontSizePreset = 'small' | 'medium' | 'large' | 'xl';

export type LanguageCode = 'ar' | 'en';

export type AppTab = 'home' | 'categories' | 'tasbeeh' | 'statistics' | 'settings';

export type CategoryId =
  | 'morning'
  | 'evening'
  | 'sleep'
  | 'waking'
  | 'after_prayer'
  | 'before_prayer'
  | 'travel'
  | 'food'
  | 'sickness'
  | 'distress'
  | 'istighfar'
  | 'ruqyah'
  | 'quran_duas'
  | 'sunnah_duas';

export interface DhikrCategory {
  id: CategoryId;
  nameAr: string;
  nameEn: string;
  descriptionAr: string;
  descriptionEn: string;
  icon: string;
  accentColor: string;
  recommendedTime?: string;
}

export interface Dhikr {
  id: string;
  categoryId: CategoryId;
  arabicText: string;
  transliteration?: string;
  translation?: string;
  virtue?: string;
  repetition: number;
  reference: string;
  audioUrl: string | null;
}

export interface TasbeehPreset {
  id: string;
  arabicText: string;
  translationEn: string;
  defaultTarget: number;
}

export interface TasbeehSession {
  id: string;
  presetId: string;
  text: string;
  count: number;
  target: number;
  completedAt: string; // ISO
  durationSeconds: number;
}

export interface DailyRecord {
  date: string; // YYYY-MM-DD
  completedDhikrIds: string[];
  completedCategoryIds: CategoryId[];
  tasbeehCount: number;
  adhkarCompletedCount: number;
  minutesSpent: number;
}

export interface NotificationSettings {
  enabled: boolean;
  morningTime: string; // HH:mm
  eveningTime: string; // HH:mm
  sleepTime: string; // HH:mm
  categoryReminders: Partial<Record<CategoryId, { enabled: boolean; time: string }>>;
  permissionGranted: boolean;
  snoozedUntil: string | null; // ISO
}

export interface StreakData {
  current: number;
  best: number;
  lastCompletedDate: string | null; // YYYY-MM-DD
  celebratedMilestones: number[];
}

export interface AppSettings {
  theme: ThemeMode;
  fontSize: FontSizePreset;
  language: LanguageCode;
  showTranslation: boolean;
  showTransliteration: boolean;
  hapticsEnabled: boolean;
  soundEnabled: boolean;
  playbackSpeed: 0.75 | 1 | 1.25;
  notifications: NotificationSettings;
}

export interface AppState {
  dailyProgress: Record<string, Record<string, number>>; // date -> dhikrId -> count
  dailyRecords: Record<string, DailyRecord>; // date -> record
  favorites: string[]; // dhikrIds
  recentSearches: string[];
  tasbeehSessions: TasbeehSession[];
  totalTasbeehCount: number;
  activeTasbeehCount: number;
  activeTasbeehPresetId: string;
  activeTasbeehTarget: number;
  streak: StreakData;
  dhikrCompletionCounts: Record<string, number>; // dhikrId -> total completions
  settings: AppSettings;
  hasSeenOnboarding: boolean;
}
