export const APP_ASSETS = {
  heroDawn: '/src/assets/images/hero_dawn_mosque_1797899674934.jpg',
  onboardingGeometric: '/src/assets/images/onboarding_geometric_art_1797899675447.jpg',
  shareCardTexture: '/src/assets/images/share_card_texture_1797899676112.jpg',
} as const;

export const STORAGE_KEY = 'adhkar_pro_state_v1';

export const MILESTONE_DAYS = [7, 30, 100] as const;

export const FONT_SIZE_SCALES: Record<'small' | 'medium' | 'large' | 'xl', { arabic: string; label: string; labelEn: string }> = {
  small: { arabic: 'text-[20px] leading-[1.95]', label: 'صغير', labelEn: 'Small' },
  medium: { arabic: 'text-[24px] leading-[2.05]', label: 'متوسط', labelEn: 'Medium' },
  large: { arabic: 'text-[28px] leading-[2.1]', label: 'كبير', labelEn: 'Large' },
  xl: { arabic: 'text-[32px] leading-[2.15]', label: 'كبير جداً', labelEn: 'XL' },
};
