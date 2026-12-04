/** Apply an alpha (0..1) to a #RRGGBB or #RRGGBBAA colour, like Flutter's withValues(alpha:). */
export function withAlpha(hex: string, alpha: number): string {
  const base = hex.length === 9 ? hex.slice(0, 7) : hex;
  const a = Math.round(Math.max(0, Math.min(1, alpha)) * 255)
    .toString(16)
    .padStart(2, '0')
    .toUpperCase();
  return `${base}${a}`;
}
