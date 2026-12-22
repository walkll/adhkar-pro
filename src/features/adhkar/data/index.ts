import type { CategoryId, Dhikr } from '../../../core/types';
import { ADHKAR_CATEGORIES, TASBEEH_PRESETS } from './categories';
import { MORNING_EVENING_ADHKAR } from './adhkarMorningEvening';
import { DAILY_ADHKAR } from './adhkarDaily';
import { LIFE_ADHKAR } from './adhkarLife';
import { DUAS_AND_RUQYAH_ADHKAR } from './adhkarDuas';

export { ADHKAR_CATEGORIES, TASBEEH_PRESETS };

export const ALL_ADHKAR: Dhikr[] = [
  ...MORNING_EVENING_ADHKAR,
  ...DAILY_ADHKAR,
  ...LIFE_ADHKAR,
  ...DUAS_AND_RUQYAH_ADHKAR,
];

export function getAdhkarByCategory(categoryId: CategoryId): Dhikr[] {
  return ALL_ADHKAR.filter((item) => item.categoryId === categoryId);
}

export function getCategoryById(categoryId: CategoryId) {
  return ADHKAR_CATEGORIES.find((cat) => cat.id === categoryId);
}

export function getDhikrById(id: string): Dhikr | undefined {
  return ALL_ADHKAR.find((item) => item.id === id);
}

export function getDailyFeaturedDhikr(dateStr: string): Dhikr {
  let hash = 0;
  for (let i = 0; i < dateStr.length; i++) {
    hash = (hash * 31 + dateStr.charCodeAt(i)) >>> 0;
  }
  return ALL_ADHKAR[hash % ALL_ADHKAR.length];
}
