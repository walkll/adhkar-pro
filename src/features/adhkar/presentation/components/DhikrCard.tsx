import React, { useRef, useState } from 'react';
import {
  Check,
  ChevronDown,
  ChevronUp,
  Copy,
  Pause,
  Play,
  RotateCcw,
  Share2,
  Star,
} from 'lucide-react';
import { FONT_SIZE_SCALES } from '../../../../core/constants/assets';
import { STRINGS } from '../../../../core/constants/strings';
import type { Dhikr } from '../../../../core/types';
import { playRecitationSpeech, stopRecitationSpeech } from '../../../../core/utils/audioHaptics';
import { useAppState } from '../../../../shared/context/AppStateContext';
import { getCategoryById } from '../../data';

interface DhikrCardProps {
  dhikr: Dhikr;
  showCategoryLabel?: boolean;
  onShare: (dhikr: Dhikr) => void;
  index?: number;
}

export const DhikrCard: React.FC<DhikrCardProps> = ({
  dhikr,
  showCategoryLabel = false,
  onShare,
  index,
}) => {
  const {
    state,
    getDhikrCountToday,
    incrementDhikr,
    resetDhikr,
    toggleFavorite,
    updateSettings,
  } = useAppState();

  const lang = state.settings.language;
  const t = STRINGS[lang];
  const count = getDhikrCountToday(dhikr.id);
  const isComplete = count >= dhikr.repetition;
  const isFavorite = state.favorites.includes(dhikr.id);
  const progress = Math.min(100, (count / dhikr.repetition) * 100);
  const category = getCategoryById(dhikr.categoryId);

  const [refOpen, setRefOpen] = useState(false);
  const [copied, setCopied] = useState(false);
  const [isPlaying, setIsPlaying] = useState(false);
  const longPressTimer = useRef<number | null>(null);

  const fontScale = FONT_SIZE_SCALES[state.settings.fontSize].arabic;

  const handleCopy = async (e: React.MouseEvent) => {
    e.stopPropagation();
    const text = `${dhikr.arabicText}\n\n— ${dhikr.reference}\n(Adhkar Pro)`;
    try {
      await navigator.clipboard.writeText(text);
      setCopied(true);
      window.setTimeout(() => setCopied(false), 1800);
    } catch {
      // Fallback ignored gracefully
    }
  };

  const handleAudioToggle = (e: React.MouseEvent) => {
    e.stopPropagation();
    if (isPlaying) {
      stopRecitationSpeech();
      setIsPlaying(false);
      return;
    }
    const ok = playRecitationSpeech(dhikr.arabicText, state.settings.playbackSpeed, () => {
      setIsPlaying(false);
    });
    if (ok) {
      setIsPlaying(true);
    }
  };

  const cycleSpeed = (e: React.MouseEvent) => {
    e.stopPropagation();
    const speeds: Array<0.75 | 1 | 1.25> = [0.75, 1, 1.25];
    const next = speeds[(speeds.indexOf(state.settings.playbackSpeed) + 1) % speeds.length];
    updateSettings({ playbackSpeed: next });
    if (isPlaying) {
      playRecitationSpeech(dhikr.arabicText, next, () => setIsPlaying(false));
    }
  };

  const startLongPress = () => {
    if (count === 0) return;
    longPressTimer.current = window.setTimeout(() => {
      resetDhikr(dhikr.id);
    }, 650);
  };

  const cancelLongPress = () => {
    if (longPressTimer.current !== null) {
      window.clearTimeout(longPressTimer.current);
      longPressTimer.current = null;
    }
  };

  return (
    <article
      className={`rounded-2xl border transition-colors duration-200 overflow-hidden ${
        isComplete
          ? 'bg-emerald-soft border-emerald-700/25 dark:border-emerald-500/30'
          : 'bg-surface border-hairline'
      }`}
    >
      {/* Interactive reading area — tap to count */}
      <div
        role="button"
        tabIndex={0}
        onClick={() => incrementDhikr(dhikr.id)}
        onKeyDown={(e) => {
          if (e.key === 'Enter' || e.key === ' ') {
            e.preventDefault();
            incrementDhikr(dhikr.id);
          }
        }}
        onPointerDown={startLongPress}
        onPointerUp={cancelLongPress}
        onPointerLeave={cancelLongPress}
        aria-label={`${t.tapToCount} ${count} ${t.of} ${dhikr.repetition}`}
        className="w-full text-start p-5 sm:p-6 cursor-pointer select-none focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-emerald-700/60"
      >
        {/* Quiet unboxed top metadata row */}
        <div className="flex items-center justify-between gap-3 mb-4">
          <div className="flex items-center gap-2 text-xs text-muted min-w-0">
            {typeof index === 'number' && (
              <span className="tabular-nums font-semibold text-gold-brand">
                {String(index + 1).padStart(2, '0')}
              </span>
            )}
            {showCategoryLabel && category && (
              <>
                {typeof index === 'number' && <span aria-hidden="true">·</span>}
                <span className="truncate font-medium text-secondary">
                  {lang === 'ar' ? category.nameAr : category.nameEn}
                </span>
              </>
            )}
            {isComplete && (
              <>
                <span aria-hidden="true">·</span>
                <span className="inline-flex items-center gap-1 text-emerald-brand font-semibold whitespace-nowrap">
                  <Check className="w-3.5 h-3.5" />
                  {t.completedBadge}
                </span>
              </>
            )}
          </div>

          <div className="flex items-center gap-1 shrink-0">
            <button
              type="button"
              onClick={(e) => {
                e.stopPropagation();
                toggleFavorite(dhikr.id);
              }}
              aria-label={isFavorite ? 'Remove favorite' : 'Add favorite'}
              className="min-h-[40px] min-w-[40px] flex items-center justify-center rounded-xl hover:bg-black/5 dark:hover:bg-white/10 transition-colors"
            >
              <Star
                className={`w-[18px] h-[18px] transition-colors ${
                  isFavorite ? 'fill-[#D4AF37] text-[#D4AF37]' : 'text-muted'
                }`}
              />
            </button>
          </div>
        </div>

        {/* Arabic Dhikr Text */}
        <p className={`font-arabic-body text-primary font-normal ${fontScale}`} dir="rtl">
          {dhikr.arabicText}
        </p>

        {/* Optional transliteration & translation */}
        {state.settings.showTransliteration && dhikr.transliteration && (
          <p className="mt-3 text-sm text-secondary italic leading-relaxed" dir="ltr">
            {dhikr.transliteration}
          </p>
        )}
        {state.settings.showTranslation && dhikr.translation && (
          <p className="mt-2.5 text-sm text-secondary leading-relaxed" dir="ltr">
            {dhikr.translation}
          </p>
        )}

        {/* Linear progress bar */}
        <div className="mt-5 h-1.5 w-full rounded-full bg-black/6 dark:bg-white/10 overflow-hidden">
          <div
            className="h-full rounded-full transition-all duration-200 ease-out"
            style={{
              width: `${progress}%`,
              backgroundColor: isComplete ? '#0F5132' : '#D4AF37',
            }}
          />
        </div>

        {/* Counter summary line */}
        <div className="mt-3 flex items-center justify-between gap-4">
          <div className="text-sm font-semibold tabular-nums flex items-center gap-1.5">
            <span className={isComplete ? 'text-emerald-brand' : 'text-primary'}>{count}</span>
            <span className="text-muted">/</span>
            <span className="text-secondary">{dhikr.repetition}</span>
            <span className="text-xs font-normal text-muted ms-1">
              {isComplete ? t.completedBadge : t.tapToCount}
            </span>
          </div>

          {count > 0 && (
            <button
              type="button"
              onClick={(e) => {
                e.stopPropagation();
                resetDhikr(dhikr.id);
              }}
              aria-label={t.resetCounter}
              className="min-h-[36px] px-2.5 inline-flex items-center gap-1 text-xs font-medium text-muted hover:text-primary rounded-lg hover:bg-black/5 dark:hover:bg-white/10 transition-colors whitespace-nowrap"
            >
              <RotateCcw className="w-3.5 h-3.5" />
              <span>{t.resetCounter}</span>
            </button>
          )}
        </div>
      </div>

      {/* Subtle hairline action footer */}
      <div className="px-4 sm:px-5 py-2 border-t border-hairline flex items-center justify-between gap-2 bg-black/[0.015] dark:bg-white/[0.02]">
        <button
          type="button"
          onClick={() => setRefOpen((v) => !v)}
          className="min-h-[40px] inline-flex items-center gap-1.5 text-xs font-medium text-secondary hover:text-primary transition-colors whitespace-nowrap"
        >
          <span>{t.reference}</span>
          {refOpen ? <ChevronUp className="w-3.5 h-3.5" /> : <ChevronDown className="w-3.5 h-3.5" />}
        </button>

        <div className="flex items-center gap-0.5 shrink-0">
          <button
            type="button"
            onClick={handleAudioToggle}
            aria-label={isPlaying ? t.audioPause : t.audioPlay}
            className="min-h-[40px] px-2.5 inline-flex items-center gap-1 text-xs font-medium text-secondary hover:text-emerald-brand rounded-lg hover:bg-black/5 dark:hover:bg-white/10 transition-colors whitespace-nowrap"
          >
            {isPlaying ? <Pause className="w-3.5 h-3.5" /> : <Play className="w-3.5 h-3.5" />}
            <span className="hidden sm:inline">{isPlaying ? t.audioPause : t.audioPlay}</span>
          </button>

          <button
            type="button"
            onClick={cycleSpeed}
            aria-label={t.audioSpeed}
            className="min-h-[40px] px-2 text-xs font-medium tabular-nums text-muted hover:text-primary rounded-lg hover:bg-black/5 dark:hover:bg-white/10 transition-colors whitespace-nowrap"
          >
            {state.settings.playbackSpeed}x
          </button>

          <button
            type="button"
            onClick={handleCopy}
            aria-label={t.copyText}
            className="min-h-[40px] min-w-[40px] flex items-center justify-center text-secondary hover:text-primary rounded-lg hover:bg-black/5 dark:hover:bg-white/10 transition-colors"
            title={copied ? t.copied : t.copyText}
          >
            {copied ? (
              <Check className="w-4 h-4 text-emerald-brand" />
            ) : (
              <Copy className="w-4 h-4" />
            )}
          </button>

          <button
            type="button"
            onClick={(e) => {
              e.stopPropagation();
              onShare(dhikr);
            }}
            aria-label={t.shareCard}
            className="min-h-[40px] min-w-[40px] flex items-center justify-center text-secondary hover:text-primary rounded-lg hover:bg-black/5 dark:hover:bg-white/10 transition-colors"
          >
            <Share2 className="w-4 h-4" />
          </button>
        </div>
      </div>

      {/* Collapsible Hadith / Source Reference */}
      {refOpen && (
        <div className="px-5 py-3.5 border-t border-hairline bg-surface-subtle text-xs leading-relaxed text-secondary space-y-1.5 animate-soft-enter">
          <p className="font-semibold text-primary">{dhikr.reference}</p>
          {dhikr.virtue && <p className="text-secondary">{dhikr.virtue}</p>}
        </div>
      )}
    </article>
  );
};
