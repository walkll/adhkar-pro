import { APP_ASSETS } from '../constants/assets';
import type { Dhikr } from '../types';

function wrapLines(ctx: CanvasRenderingContext2D, text: string, maxWidth: number): string[] {
  const words = text.split(/\s+/);
  const lines: string[] = [];
  let current = '';
  for (const word of words) {
    const test = current ? `${current} ${word}` : word;
    if (ctx.measureText(test).width > maxWidth && current) {
      lines.push(current);
      current = word;
    } else {
      current = test;
    }
  }
  if (current) lines.push(current);
  return lines;
}

export async function renderDhikrShareCard(
  dhikr: Dhikr,
  categoryNameAr: string
): Promise<string> {
  const width = 1080;
  const height = 1080;
  const canvas = document.createElement('canvas');
  canvas.width = width;
  canvas.height = height;
  const ctx = canvas.getContext('2d');
  if (!ctx) {
    throw new Error('Canvas 2D context unavailable');
  }

  // Fallback emerald radial gradient background
  const grad = ctx.createRadialGradient(width / 2, height / 2, 120, width / 2, height / 2, 760);
  grad.addColorStop(0, '#14623E');
  grad.addColorStop(1, '#08291A');
  ctx.fillStyle = grad;
  ctx.fillRect(0, 0, width, height);

  // Attempt to paint generated emerald/gold corner ornament texture
  await new Promise<void>((resolve) => {
    const img = new Image();
    img.crossOrigin = 'anonymous';
    img.onload = () => {
      ctx.drawImage(img, 0, 0, width, height);
      ctx.fillStyle = 'rgba(7, 36, 23, 0.28)';
      ctx.fillRect(0, 0, width, height);
      resolve();
    };
    img.onerror = () => resolve();
    img.src = APP_ASSETS.shareCardTexture;
  });

  // Subtle inner gold hairline frame
  ctx.strokeStyle = 'rgba(212, 175, 55, 0.42)';
  ctx.lineWidth = 2;
  ctx.strokeRect(72, 72, width - 144, height - 144);

  // Wait for fonts if available
  if (document.fonts && document.fonts.ready) {
    await document.fonts.ready;
  }

  ctx.direction = 'rtl';
  ctx.textAlign = 'center';
  ctx.textBaseline = 'middle';

  // Category header
  ctx.fillStyle = '#E5C558';
  ctx.font = '600 28px Cairo, sans-serif';
  ctx.fillText(categoryNameAr, width / 2, 175);

  // Divider ornament
  ctx.strokeStyle = 'rgba(212, 175, 55, 0.55)';
  ctx.lineWidth = 1.5;
  ctx.beginPath();
  ctx.moveTo(width / 2 - 90, 218);
  ctx.lineTo(width / 2 + 90, 218);
  ctx.stroke();

  // Main Arabic dhikr text sized cleanly for length
  const textLen = dhikr.arabicText.length;
  const fontSize = textLen > 320 ? 34 : textLen > 180 ? 40 : textLen > 90 ? 46 : 54;
  const lineHeight = fontSize * 1.85;
  ctx.fillStyle = '#FAF9F6';
  ctx.font = `700 ${fontSize}px Amiri, "Noto Naskh Arabic", serif`;
  const lines = wrapLines(ctx, dhikr.arabicText, width - 220).slice(0, 9);
  const blockHeight = lines.length * lineHeight;
  let y = height / 2 - blockHeight / 2 + lineHeight / 2 - 16;

  for (const line of lines) {
    ctx.fillText(line, width / 2, y);
    y += lineHeight;
  }

  // Reference footer
  ctx.fillStyle = 'rgba(250, 249, 246, 0.78)';
  ctx.font = '500 24px Cairo, sans-serif';
  ctx.fillText(dhikr.reference, width / 2, height - 210);

  // Repetition indicator if > 1
  if (dhikr.repetition > 1) {
    ctx.fillStyle = '#D4AF37';
    ctx.font = '600 22px Cairo, sans-serif';
    ctx.fillText(`التكرار: ${dhikr.repetition} مرات`, width / 2, height - 164);
  }

  // Brand footer
  ctx.fillStyle = 'rgba(229, 197, 88, 0.9)';
  ctx.font = '600 24px Cairo, sans-serif';
  ctx.fillText('Adhkar Pro  ·  أذكار المسلم', width / 2, height - 110);

  return canvas.toDataURL('image/png');
}
