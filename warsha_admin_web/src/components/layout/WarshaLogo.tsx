import { useEffect, useState } from 'react';
import logoSrc from '@/assets/logo.png';

let cachedDataUrl: string | null = null;
const listeners = new Set<(url: string) => void>();

function processLogo() {
  if (cachedDataUrl || typeof document === 'undefined') return;
  const img = new Image();
  img.crossOrigin = 'anonymous';
  img.onload = () => {
    const canvas = document.createElement('canvas');
    canvas.width = img.naturalWidth;
    canvas.height = img.naturalHeight;
    const ctx = canvas.getContext('2d');
    if (!ctx) return;
    ctx.drawImage(img, 0, 0);
    const data = ctx.getImageData(0, 0, canvas.width, canvas.height);
    const px = data.data;
    for (let i = 0; i < px.length; i += 4) {
      const mn = Math.min(px[i], px[i + 1], px[i + 2]);
      if (mn > 238) {
        px[i + 3] = 0;
      } else if (mn > 198) {
        px[i + 3] = Math.round(((238 - mn) / 40) * 255);
      }
    }
    ctx.putImageData(data, 0, 0);
    cachedDataUrl = canvas.toDataURL('image/png');
    listeners.forEach((l) => l(cachedDataUrl as string));
  };
  img.src = logoSrc;
}

interface WarshaLogoProps {
  size: number;
  className?: string;
}

export function WarshaLogo({ size, className = '' }: WarshaLogoProps) {
  // Lazy initialiser picks up the cache immediately if it exists at mount time.
  const [url, setUrl] = useState<string | null>(() => cachedDataUrl);

  useEffect(() => {
    // If the cache was already filled (either at init or by another instance),
    // update our local state but do NOT call setState synchronously here.
    // Instead register a listener so any async completion also reaches us.
    if (!cachedDataUrl) {
      listeners.add(setUrl);
      processLogo();
    }
    return () => { listeners.delete(setUrl); };
  }, []);

  return (
    <img
      src={url ?? logoSrc}
      alt="Warsha logo"
      className={`object-contain ${className}`}
      style={{ width: size, height: size }}
    />
  );
}
