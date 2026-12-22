import React from 'react';
import { Award } from 'lucide-react';
import { STRINGS } from '../../../../core/constants/strings';
import { useAppState } from '../../../../shared/context/AppStateContext';

export const MilestoneModal: React.FC = () => {
  const { activeMilestone, dismissMilestone, state } = useAppState();
  if (activeMilestone === null) return null;

  const lang = state.settings.language;
  const t = STRINGS[lang];

  return (
    <div className="fixed inset-0 z-50 flex items-center justify-center p-4 bg-black/55 backdrop-blur-sm animate-modal-fade">
      <div className="w-full max-w-sm rounded-3xl bg-surface border border-subtle p-7 text-center space-y-5 animate-modal-rise">
        <div className="w-16 h-16 rounded-2xl bg-gold-soft flex items-center justify-center mx-auto">
          <Award className="w-9 h-9 text-gold-brand" />
        </div>
        <div className="space-y-1.5">
          <h3 className="font-display text-2xl font-bold text-primary">{t.milestoneTitle}</h3>
          <p className="text-sm text-secondary">
            {lang === 'ar'
              ? `أتممت سلسلة مواظبة متواصلة لمدة ${activeMilestone} يوماً. نسأل الله لك الثبات والبركة.`
              : `You reached a ${activeMilestone}-day consistency streak. May Allah bless your perseverance.`}
          </p>
        </div>
        <button
          type="button"
          onClick={dismissMilestone}
          className="w-full min-h-[48px] rounded-xl bg-emerald-brand text-white text-sm font-semibold"
        >
          {t.milestoneClose}
        </button>
      </div>
    </div>
  );
};
