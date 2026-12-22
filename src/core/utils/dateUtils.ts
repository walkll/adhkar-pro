import type { LanguageCode } from '../types';

export function getTodayKey(date: Date = new Date()): string {
  const year = date.getFullYear();
  const month = String(date.getMonth() + 1).padStart(2, '0');
  const day = String(date.getDate()).padStart(2, '0');
  return `${year}-${month}-${day}`;
}

export function getOffsetDateKey(daysOffset: number, from: Date = new Date()): string {
  const d = new Date(from);
  d.setDate(d.getDate() + daysOffset);
  return getTodayKey(d);
}

export function getHijriDateLabel(language: LanguageCode, date: Date = new Date()): string {
  try {
    const locale =
      language === 'ar'
        ? 'ar-SA-u-ca-islamic-umalqura-nu-latn'
        : 'en-US-u-ca-islamic-umalqura';
    return new Intl.DateTimeFormat(locale, {
      weekday: 'long',
      day: 'numeric',
      month: 'long',
      year: 'numeric',
    }).format(date);
  } catch {
    return date.toLocaleDateString(language === 'ar' ? 'ar-SA' : 'en-US', {
      weekday: 'long',
      day: 'numeric',
      month: 'long',
      year: 'numeric',
    });
  }
}

export function getDayPeriod(date: Date = new Date()): 'morning' | 'afternoon' | 'evening' | 'night' {
  const hour = date.getHours();
  if (hour >= 4 && hour < 12) return 'morning';
  if (hour >= 12 && hour < 16) return 'afternoon';
  if (hour >= 16 && hour < 21) return 'evening';
  return 'night';
}

export function getWeekdayShortLabel(dateKey: string, language: LanguageCode): string {
  const [y, m, d] = dateKey.split('-').map(Number);
  const date = new Date(y, m - 1, d);
  return new Intl.DateTimeFormat(language === 'ar' ? 'ar-EG' : 'en-US', {
    weekday: 'short',
  }).format(date);
}

export function getLastNDaysKeys(n: number): string[] {
  const keys: string[] = [];
  for (let i = n - 1; i >= 0; i--) {
    keys.push(getOffsetDateKey(-i));
  }
  return keys;
}

export function formatTimeReadable(hhmm: string, language: LanguageCode): string {
  const [hStr, mStr] = hhmm.split(':');
  const h = Number(hStr);
  const m = Number(mStr);
  const periodAr = h >= 12 ? 'م' : 'ص';
  const periodEn = h >= 12 ? 'PM' : 'AM';
  const h12 = h % 12 === 0 ? 12 : h % 12;
  const mPad = String(m).padStart(2, '0');
  return language === 'ar' ? `${h12}:${mPad} ${periodAr}` : `${h12}:${mPad} ${periodEn}`;
}
