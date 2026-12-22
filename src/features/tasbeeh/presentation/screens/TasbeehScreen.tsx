import React, { useMemo, useRef, useState } from 'react';
import { Check, History, RotateCcw } from 'lucide-react';
import { STRINGS } from '../../../../core/constants/strings';
import { useAppState } from '../../../../shared/context/AppStateContext';
import { TASBEEH_PRESETS } from '../../../adhkar/data';

export const TasbeehScreen: React.FC = () => {
  const {
    state,
    incrementTasbeeh,
    setTasbeehPreset,
    setTasbeehTarget,
    resetTasbeeh,
  } = useAppState();

  const lang = state.settings.language;
  const t = STRINGS[lang];

  const [rippleKey, setRippleKey] = useState(0);
  const [showResetModal, setShowResetModal] = useState(false);
  const [customTargetInput, setCustomTargetInput] = useState('');
  const [showCustomInput, setShowCustomInput] = useState(false);
  const [justCompleted, setJustCompleted] = useState(false);
  const sessionStartRef = useRef<number>(Date.now());

  const preset = useMemo(
    () =>
      TASBEEH_PRESETS.find((p) => p.id === state.activeTasbeehPresetId) ?? TASBEEH_PRESETS[0],
    [state.activeTasbeehPresetId]
  );

  const count = state.activeTasbeehCount;
  const target = state.activeTasbeehTarget;
  const ratio = Math.min(1, count / Math.max(1, target));
  const radius = 118;
  const circumference = 2 * Math.PI * radius;
  const dashOffset = circumference * (1 - ratio);

  const handleTap = () => {
    setRippleKey((k) => k + 1);
    const hit = incrementTasbeeh();
    if (hit) {
      setJustCompleted(true);
      window.setTimeout(() => setJustCompleted(false), 1800);
    }
  };

  const handleReset = (saveSession: boolean) => {
    const durationSeconds = Math.max(1, Math.round((Date.now() - sessionStartRef.current) / 1000));
    resetTasbeeh(saveSession, durationSeconds);
    sessionStartRef.current = Date.now();
    setShowResetModal(false);
    setJustCompleted(false);
  };

  const applyCustomTarget = (e: React.FormEvent) => {
    e.preventDefault();
    const num = Number(customTargetInput);
    if (Number.isFinite(num) && num >= 1 && num <= 9999) {
      setTasbeehTarget(num);
      setShowCustomInput(false);
      setCustomTargetInput('');
    }
  };

  return (
    <div className="space-y-8 animate-soft-enter">
      {/* Header */}
      <div className="flex flex-col sm:flex-row sm:items-end justify-between gap-4">
        <div>
          <h1 className="font-display text-3xl font-bold text-primary">{t.tasbeehTitle}</h1>
          <p className="text-xs text-muted mt-1">
            {t.tasbeehFreeMode} · {t.totalTasbeeh}:{' '}
            <span className="tabular-nums font-semibold text-primary">
              {state.totalTasbeehCount}
            </span>
          </p>
        </div>

        {/* Target Selector */}
        <div className="flex flex-wrap items-center gap-1.5">
          {[33, 99, 100].map((val) => (
            <button
              key={val}
              type="button"
              onClick={() => {
                setTasbeehTarget(val);
                setShowCustomInput(false);
              }}
              className={`min-h-[40px] px-3.5 text-xs font-semibold tabular-nums rounded-xl transition-colors ${
                target === val && !showCustomInput
                  ? 'bg-emerald-brand text-white'
                  : 'bg-surface border border-hairline text-secondary hover:text-primary'
              }`}
            >
              {val}
            </button>
          ))}
          <button
            type="button"
            onClick={() => setShowCustomInput((v) => !v)}
            className={`min-h-[40px] px-3.5 text-xs font-semibold rounded-xl transition-colors ${
              showCustomInput || ![33, 99, 100].includes(target)
                ? 'bg-gold-soft text-gold-brand'
                : 'bg-surface border border-hairline text-secondary hover:text-primary'
            }`}
          >
            {t.customTarget}
          </button>
        </div>
      </div>

      {showCustomInput && (
        <form onSubmit={applyCustomTarget} className="flex items-center gap-2 max-w-xs">
          <input
            type="number"
            min={1}
            max={9999}
            value={customTargetInput}
            onChange={(e) => setCustomTargetInput(e.target.value)}
            placeholder="e.g. 500"
            className="flex-1 min-h-[44px] px-3.5 rounded-xl bg-surface border border-hairline text-sm tabular-nums text-primary focus:outline-none focus:border-emerald-700"
          />
          <button
            type="submit"
            className="min-h-[44px] px-4 rounded-xl bg-emerald-brand text-white text-xs font-semibold"
          >
            {t.save}
          </button>
        </form>
      )}

      {/* Main Layout: Counter + Presets & History */}
      <div className="grid grid-cols-1 lg:grid-cols-12 gap-6 items-start">
        {/* Interactive Circular Tasbeeh Pad */}
        <section className="lg:col-span-7 rounded-3xl bg-surface border border-hairline p-6 sm:p-10 flex flex-col items-center justify-center gap-6">
          <div className="text-center space-y-1.5 max-w-md">
            <p className="font-display text-2xl sm:text-3xl font-bold text-primary leading-relaxed" dir="rtl">
              {preset.arabicText}
            </p>
            {state.settings.showTranslation && (
              <p className="text-xs text-muted" dir="ltr">
                {preset.translationEn}
              </p>
            )}
          </div>

          {/* Large Tactile Circle with SVG Progress Ring */}
          <div className="relative flex items-center justify-center w-[268px] h-[268px]">
            <svg className="absolute inset-0 w-full h-full -rotate-90" viewBox="0 0 268 268">
              <circle
                cx="134"
                cy="134"
                r={radius}
                fill="none"
                stroke="currentColor"
                strokeWidth="8"
                className="text-black/[0.06] dark:text-white/[0.08]"
              />
              <circle
                cx="134"
                cy="134"
                r={radius}
                fill="none"
                stroke={count >= target ? '#D4AF37' : '#0F5132'}
                strokeWidth="8"
                strokeLinecap="round"
                strokeDasharray={circumference}
                strokeDashoffset={dashOffset}
                className="transition-all duration-200 ease-out"
              />
            </svg>

            {rippleKey > 0 && (
              <span
                key={rippleKey}
                aria-hidden="true"
                className="absolute inset-5 rounded-full border-2 border-[#D4AF37] animate-pulse-ring pointer-events-none"
              />
            )}

            <button
              type="button"
              onClick={handleTap}
              aria-label={t.tapToCount}
              className="relative z-10 w-[212px] h-[212px] rounded-full bg-surface-subtle hover:bg-emerald-soft active:scale-[0.96] transition-all duration-150 flex flex-col items-center justify-center gap-1 select-none shadow-sm border border-hairline cursor-pointer"
            >
              <span className="font-display text-6xl font-bold tabular-nums text-primary leading-none">
                {count}
              </span>
              <span className="text-xs font-medium text-muted tabular-nums mt-1">
                {t.of} {target}
              </span>
              {justCompleted && (
                <span className="mt-1 inline-flex items-center gap-1 text-xs font-semibold text-emerald-brand">
                  <Check className="w-3.5 h-3.5" />
                  {t.completedBadge}
                </span>
              )}
            </button>
          </div>

          {/* Controls */}
          <div className="flex items-center gap-3">
            <button
              type="button"
              onClick={() => {
                if (count > 0) setShowResetModal(true);
              }}
              disabled={count === 0}
              className="min-h-[44px] px-5 inline-flex items-center gap-2 rounded-xl border border-hairline bg-surface hover:bg-surface-subtle disabled:opacity-40 text-sm font-medium text-secondary transition-colors"
            >
              <RotateCcw className="w-4 h-4" />
              <span>{t.resetCounter}</span>
            </button>
          </div>
        </section>

        {/* Presets & Session History */}
        <aside className="lg:col-span-5 space-y-6">
          <div className="rounded-2xl bg-surface border border-hairline p-5 space-y-3">
            <h2 className="text-sm font-bold text-primary">
              {lang === 'ar' ? 'الأذكار المختارة' : 'Preset Dhikrs'}
            </h2>
            <div className="space-y-1.5 max-h-[300px] overflow-y-auto no-scrollbar">
              {TASBEEH_PRESETS.map((p) => {
                const active = p.id === preset.id;
                return (
                  <button
                    key={p.id}
                    type="button"
                    onClick={() => {
                      setTasbeehPreset(p.id);
                      sessionStartRef.current = Date.now();
                    }}
                    className={`w-full text-start px-3.5 py-2.5 rounded-xl transition-colors flex items-center justify-between gap-3 ${
                      active
                        ? 'bg-emerald-soft text-emerald-brand font-semibold'
                        : 'hover:bg-surface-subtle text-primary'
                    }`}
                  >
                    <span className="font-arabic-body text-base leading-relaxed" dir="rtl">
                      {p.arabicText}
                    </span>
                    <span className="text-xs tabular-nums text-muted shrink-0">
                      {p.defaultTarget}
                    </span>
                  </button>
                );
              })}
            </div>
          </div>

          <div className="rounded-2xl bg-surface border border-hairline p-5 space-y-3">
            <div className="flex items-center gap-2 text-sm font-bold text-primary">
              <History className="w-4 h-4 text-gold-brand" />
              <h2>{t.sessionHistory}</h2>
            </div>

            {state.tasbeehSessions.length === 0 ? (
              <p className="text-xs text-muted py-4 text-center">{t.noSessions}</p>
            ) : (
              <div className="divide-y divide-hairline max-h-[240px] overflow-y-auto no-scrollbar">
                {state.tasbeehSessions.slice(0, 8).map((s) => (
                  <div key={s.id} className="py-2.5 flex items-center justify-between gap-3">
                    <div className="min-w-0">
                      <p className="text-sm font-arabic-body text-primary truncate">{s.text}</p>
                      <p className="text-[11px] text-muted tabular-nums">
                        {new Date(s.completedAt).toLocaleDateString(
                          lang === 'ar' ? 'ar-EG' : 'en-US',
                          { month: 'short', day: 'numeric', hour: '2-digit', minute: '2-digit' }
                        )}
                      </p>
                    </div>
                    <span className="text-sm font-bold tabular-nums text-emerald-brand shrink-0">
                      {s.count}
                    </span>
                  </div>
                ))}
              </div>
            )}
          </div>
        </aside>
      </div>

      {/* Reset Confirmation Modal */}
      {showResetModal && (
        <div className="fixed inset-0 z-50 flex items-center justify-center p-4 bg-black/50 backdrop-blur-sm animate-modal-fade">
          <div className="w-full max-w-sm rounded-3xl bg-surface border border-hairline p-6 space-y-4 animate-modal-rise">
            <h3 className="text-lg font-bold text-primary">{t.resetConfirmTitle}</h3>
            <p className="text-sm text-secondary leading-relaxed">{t.resetConfirmBody}</p>
            <div className="flex flex-col gap-2 pt-2">
              <button
                type="button"
                onClick={() => handleReset(true)}
                className="w-full min-h-[46px] rounded-xl bg-emerald-brand text-white text-sm font-semibold hover:opacity-95 transition-opacity"
              >
                {t.saveAndReset}
              </button>
              <button
                type="button"
                onClick={() => handleReset(false)}
                className="w-full min-h-[46px] rounded-xl bg-surface-subtle text-primary text-sm font-medium hover:opacity-90 transition-opacity"
              >
                {t.resetOnly}
              </button>
              <button
                type="button"
                onClick={() => setShowResetModal(false)}
                className="w-full min-h-[44px] rounded-xl text-muted text-sm font-medium hover:text-primary transition-colors"
              >
                {t.cancel}
              </button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
};
