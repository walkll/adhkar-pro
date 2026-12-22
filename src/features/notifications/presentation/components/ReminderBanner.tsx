import React from 'react';
import { Bell, Clock, X } from 'lucide-react';
import { STRINGS } from '../../../../core/constants/strings';
import type { CategoryId } from '../../../../core/types';
import { useAppState } from '../../../../shared/context/AppStateContext';

interface ReminderBannerProps {
  onOpenCategory: (categoryId: CategoryId) => void;
}

export const ReminderBanner: React.FC<ReminderBannerProps> = ({ onOpenCategory }) => {
  const { activeReminder, dismissReminder, snoozeReminder, state } = useAppState();
  if (!activeReminder) return null;

  const t = STRINGS[state.settings.language];

  return (
    <div className="fixed top-4 inset-x-4 z-50 max-w-md mx-auto animate-modal-rise">
      <div className="rounded-2xl bg-[#0F5132] text-[#FAF9F6] p-4 shadow-xl border border-[#D4AF37]/40 flex items-start gap-3">
        <div className="w-9 h-9 rounded-xl bg-[#D4AF37]/20 flex items-center justify-center shrink-0 mt-0.5">
          <Bell className="w-4 h-4 text-[#E5C558]" />
        </div>
        <div className="flex-1 min-w-0 space-y-2.5">
          <p className="text-sm font-bold leading-snug">{activeReminder.title}</p>
          <div className="flex flex-wrap items-center gap-2">
            <button
              type="button"
              onClick={() => {
                onOpenCategory(activeReminder.categoryId);
                dismissReminder();
              }}
              className="min-h-[34px] px-3 rounded-lg bg-[#D4AF37] text-[#0B2A1B] text-xs font-bold whitespace-nowrap"
            >
              {t.startNow}
            </button>
            <button
              type="button"
              onClick={snoozeReminder}
              className="min-h-[34px] px-3 rounded-lg bg-white/15 hover:bg-white/25 text-xs font-medium inline-flex items-center gap-1 whitespace-nowrap"
            >
              <Clock className="w-3.5 h-3.5" />
              {t.snooze10}
            </button>
          </div>
        </div>
        <button
          type="button"
          onClick={dismissReminder}
          aria-label={t.close}
          className="min-h-[34px] min-w-[34px] flex items-center justify-center rounded-lg hover:bg-white/15 shrink-0"
        >
          <X className="w-4 h-4" />
        </button>
      </div>
    </div>
  );
};
