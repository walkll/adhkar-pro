import React, { useState } from 'react';
import { Bell, Flame, ShieldCheck, X } from 'lucide-react';
import { APP_ASSETS } from '../../../../core/constants/assets';
import { STRINGS } from '../../../../core/constants/strings';
import { useAppState } from '../../../../shared/context/AppStateContext';

interface OnboardingModalProps {
  open: boolean;
  onClose: () => void;
}

export const OnboardingModal: React.FC<OnboardingModalProps> = ({ open, onClose }) => {
  const { state } = useAppState();
  const lang = state.settings.language;
  const t = STRINGS[lang];
  const [step, setStep] = useState(0);

  if (!open) return null;

  const slides = [
    {
      title: lang === 'ar' ? 'أذكار أصيلة من حصن المسلم' : 'Authentic Hisn Almuslim Adhkar',
      desc:
        lang === 'ar'
          ? 'أكثر من 160 ذكراً ودعاءً مضبوطاً بالشكل وموثقاً بالمصادر الصحيحة في 14 قسماً يومياً، متاحة بالكامل بدون إنترنت.'
          : 'Over 160 vocalized, properly referenced remembrances across 14 daily categories, available 100% offline.',
      icon: ShieldCheck,
    },
    {
      title: lang === 'ar' ? 'مسبحة تفاعلية وسلاسل مواظبة' : 'Tactile Tasbeeh & Daily Streaks',
      desc:
        lang === 'ar'
          ? 'عدّاد تسبيح هادئ مع اهتزاز لمسي ونغمة إتمام لطيفة، بالإضافة إلى تتبع سلسلة مواظبتك اليومية وإنجازاتك.'
          : 'Calm Tasbeeh counter with haptic feedback and completion chime, plus daily consistency streaks and milestones.',
      icon: Flame,
    },
    {
      title: lang === 'ar' ? 'خصوصية كاملة وتذكير يومي' : 'Complete Privacy & Daily Reminders',
      desc:
        lang === 'ar'
          ? 'بدون إعلانات، بدون تتبع، وبدون أي حسابات خارجية. خصّص أوقات التنبيه والخط والمظهر الفاتح أو AMOLED كما تحب.'
          : 'Zero ads, zero tracking, zero external accounts. Customize reminder times, font sizes, and Light/Dark/AMOLED themes.',
      icon: Bell,
    },
  ];

  const current = slides[step];
  const Icon = current.icon;

  const handleClose = () => {
    setStep(0);
    onClose();
  };

  return (
    <div
      className="fixed inset-0 z-50 flex items-center justify-center p-4 bg-black/60 backdrop-blur-sm animate-modal-fade"
      onClick={handleClose}
    >
      <div
        className="w-full max-w-md rounded-3xl bg-surface border border-hairline overflow-hidden animate-modal-rise"
        onClick={(e) => e.stopPropagation()}
      >
        <div className="relative h-52 bg-[#FAF9F6]">
          <img
            src={APP_ASSETS.onboardingGeometric}
            alt={lang === 'ar' ? 'زخرفة إسلامية هندسية' : 'Islamic geometric embossing'}
            referrerPolicy="no-referrer"
            className="w-full h-full object-cover"
          />
          <button
            type="button"
            onClick={handleClose}
            aria-label={t.skip}
            className="absolute top-3 end-3 min-h-[38px] min-w-[38px] rounded-xl bg-black/35 text-white hover:bg-black/50 flex items-center justify-center backdrop-blur-sm"
          >
            <X className="w-4 h-4" />
          </button>
        </div>

        <div className="p-6 sm:p-7 space-y-5">
          <div className="w-11 h-11 rounded-2xl bg-emerald-soft text-emerald-brand flex items-center justify-center">
            <Icon className="w-5 h-5" />
          </div>

          <div className="space-y-2">
            <h2 className="font-display text-2xl font-bold text-primary">{current.title}</h2>
            <p className="text-sm text-secondary leading-relaxed">{current.desc}</p>
          </div>

          <div className="flex items-center justify-between pt-2">
            <div className="flex items-center gap-1.5">
              {slides.map((_, idx) => (
                <button
                  key={idx}
                  type="button"
                  onClick={() => setStep(idx)}
                  aria-label={`Slide ${idx + 1}`}
                  className={`h-1.5 rounded-full transition-all ${
                    idx === step ? 'w-6 bg-emerald-brand' : 'w-2 bg-black/15 dark:bg-white/20'
                  }`}
                />
              ))}
            </div>

            <div className="flex items-center gap-2">
              {step < slides.length - 1 ? (
                <button
                  type="button"
                  onClick={() => setStep((s) => s + 1)}
                  className="min-h-[44px] px-5 rounded-xl bg-emerald-brand text-white text-sm font-semibold"
                >
                  {t.next}
                </button>
              ) : (
                <button
                  type="button"
                  onClick={handleClose}
                  className="min-h-[44px] px-5 rounded-xl bg-emerald-brand text-white text-sm font-semibold"
                >
                  {t.getStarted}
                </button>
              )}
            </div>
          </div>
        </div>
      </div>
    </div>
  );
};
