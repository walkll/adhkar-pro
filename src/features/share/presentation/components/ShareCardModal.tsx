import React, { useEffect, useState } from 'react';
import { Check, Copy, Download, Share2, X } from 'lucide-react';
import { STRINGS } from '../../../../core/constants/strings';
import type { Dhikr } from '../../../../core/types';
import { renderDhikrShareCard } from '../../../../core/utils/shareCardCanvas';
import { useAppState } from '../../../../shared/context/AppStateContext';
import { getCategoryById } from '../../../adhkar/data';

interface ShareCardModalProps {
  dhikr: Dhikr | null;
  onClose: () => void;
}

export const ShareCardModal: React.FC<ShareCardModalProps> = ({ dhikr, onClose }) => {
  const { state } = useAppState();
  const lang = state.settings.language;
  const t = STRINGS[lang];

  const [previewUrl, setPreviewUrl] = useState<string | null>(null);
  const [rendering, setRendering] = useState(false);
  const [copied, setCopied] = useState(false);

  const category = dhikr ? getCategoryById(dhikr.categoryId) : null;

  useEffect(() => {
    if (!dhikr || !category) return;
    let active = true;
    setRendering(true);
    renderDhikrShareCard(dhikr, category.nameAr)
      .then((url) => {
        if (active) setPreviewUrl(url);
      })
      .catch(() => {
        if (active) setPreviewUrl(null);
      })
      .finally(() => {
        if (active) setRendering(false);
      });
    return () => {
      active = false;
    };
  }, [dhikr, category]);

  if (!dhikr || !category) return null;

  const plainText = `${dhikr.arabicText}\n\n— ${dhikr.reference}\n(${t.appName} · ${t.appTitleArabic})`;

  const handleDownload = () => {
    if (!previewUrl) return;
    const link = document.createElement('a');
    link.href = previewUrl;
    link.download = `adhkar-${dhikr.id}.png`;
    document.body.appendChild(link);
    link.click();
    link.remove();
  };

  const handleCopy = async () => {
    try {
      await navigator.clipboard.writeText(plainText);
      setCopied(true);
      window.setTimeout(() => setCopied(false), 1800);
    } catch {
      // Ignore
    }
  };

  const handleNativeShare = async () => {
    if (navigator.share) {
      try {
        await navigator.share({ title: t.appName, text: plainText });
      } catch {
        // User dismissed share sheet
      }
    } else {
      handleCopy();
    }
  };

  return (
    <div
      className="fixed inset-0 z-50 flex items-center justify-center p-4 bg-black/60 backdrop-blur-sm animate-modal-fade"
      onClick={onClose}
    >
      <div
        className="w-full max-w-md rounded-3xl bg-surface border border-hairline overflow-hidden animate-modal-rise"
        onClick={(e) => e.stopPropagation()}
      >
        <div className="px-5 py-4 border-b border-hairline flex items-center justify-between">
          <h3 className="text-base font-bold text-primary">{t.shareCard}</h3>
          <button
            type="button"
            onClick={onClose}
            aria-label={t.close}
            className="min-h-[40px] min-w-[40px] flex items-center justify-center rounded-xl hover:bg-surface-subtle text-secondary"
          >
            <X className="w-5 h-5" />
          </button>
        </div>

        <div className="p-5 space-y-5">
          <div className="aspect-square w-full rounded-2xl overflow-hidden bg-[#0F5132] flex items-center justify-center border border-hairline">
            {previewUrl && !rendering ? (
              <img
                src={previewUrl}
                alt={category.nameAr}
                className="w-full h-full object-contain"
              />
            ) : (
              <p className="text-xs text-[#E5C558] font-medium">
                {lang === 'ar' ? 'جارٍ تصميم البطاقة...' : 'Rendering share card...'}
              </p>
            )}
          </div>

          <div className="grid grid-cols-1 gap-2">
            <button
              type="button"
              onClick={handleDownload}
              disabled={!previewUrl}
              className="w-full min-h-[46px] rounded-xl bg-emerald-brand text-white text-sm font-semibold inline-flex items-center justify-center gap-2 disabled:opacity-50"
            >
              <Download className="w-4 h-4" />
              <span>{t.shareAsImage}</span>
            </button>

            <div className="grid grid-cols-2 gap-2">
              <button
                type="button"
                onClick={handleNativeShare}
                className="min-h-[44px] rounded-xl bg-surface-subtle text-primary text-xs font-semibold inline-flex items-center justify-center gap-1.5"
              >
                <Share2 className="w-4 h-4" />
                <span>{t.shareAsText}</span>
              </button>
              <button
                type="button"
                onClick={handleCopy}
                className="min-h-[44px] rounded-xl bg-surface-subtle text-primary text-xs font-semibold inline-flex items-center justify-center gap-1.5"
              >
                {copied ? <Check className="w-4 h-4 text-emerald-brand" /> : <Copy className="w-4 h-4" />}
                <span>{copied ? t.copied : t.copyText}</span>
              </button>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
};
