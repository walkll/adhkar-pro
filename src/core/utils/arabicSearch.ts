const ARABIC_DIACRITICS = /[\u0617-\u061A\u064B-\u0652\u0653-\u065F\u0670\u06D6-\u06ED]/g;

export function normalizeArabic(text: string): string {
  return text
    .replace(ARABIC_DIACRITICS, '')
    .replace(/[أإآٱ]/g, 'ا')
    .replace(/ة/g, 'ه')
    .replace(/ى/g, 'ي')
    .replace(/[﴿﴾]/g, '')
    .replace(/\s+/g, ' ')
    .trim()
    .toLowerCase();
}

export function matchesSearch(query: string, ...fields: Array<string | undefined>): boolean {
  const normalizedQuery = normalizeArabic(query);
  if (!normalizedQuery) return true;
  return fields.some((field) => field && normalizeArabic(field).includes(normalizedQuery));
}
