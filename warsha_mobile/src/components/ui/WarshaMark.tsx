/**
 * The Warsha logo: the orange winged W with the gear and crossed wrenches,
 * cut out of its black square so it sits on the light and dark backgrounds
 * alike. `size` is the width; the height follows the artwork (942:496,
 * including a small transparent margin). The same file is the native launch
 * screen image, so the in-app splash hands off without a jump.
 */
import { Image } from 'expo-image';

const LOGO = require('../../../assets/brand/warsha-logo.png');
export const MARK_ASPECT = 496 / 942;

export function WarshaMark({ size = 120 }: { size?: number; ink?: string; accent?: string }) {
  return (
    <Image
      source={LOGO}
      style={{ width: size, height: size * MARK_ASPECT }}
      contentFit="contain"
      accessible
      accessibilityRole="image"
      accessibilityLabel="Warsha ورشة"
    />
  );
}
