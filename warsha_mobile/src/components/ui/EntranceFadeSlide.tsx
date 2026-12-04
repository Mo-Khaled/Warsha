/** Fade + slide-up on mount. Port of core/widgets/animations/entrance_fade_slide.dart. */
import type { ReactNode } from 'react';
import Animated, { FadeInDown } from 'react-native-reanimated';

export function EntranceFadeSlide({ children, delay = 0, duration = 350 }: { children: ReactNode; delay?: number; duration?: number }) {
  return <Animated.View entering={FadeInDown.delay(delay).duration(duration)}>{children}</Animated.View>;
}
