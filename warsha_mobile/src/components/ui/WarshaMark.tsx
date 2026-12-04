/**
 * The "W + turbo" mark, redrawn for the identity: one flat ink (text-primary,
 * so it inverts in dark mode), cut terminals, no bevel or shadow. The only
 * colour is the turbine, in the accent. The W keeps the original's inline
 * stripe; the exhaust clouds became three speed lines so it holds at icon size.
 * `size` is the width; the height follows the 150:92 artboard.
 */
import Svg, { Circle, ClipPath, Defs, G, Mask, Path, Polyline, Rect } from 'react-native-svg';
import { useTheme } from '@/theme/ThemeProvider';

const W = '6,-4 40,100 60,54 80,100 103,38';
const BLADES = [0, 60, 120, 180, 240, 300];

export function WarshaMark({ size = 120, ink, accent }: { size?: number; ink?: string; accent?: string }) {
  const { colors } = useTheme();
  const fg = ink ?? colors.textPrimary;
  const turbine = accent ?? colors.accent;
  return (
    <Svg width={size} height={(size * 92) / 150} viewBox="2 10 150 92" accessible accessibilityRole="image" accessibilityLabel="Warsha ورشة">
      <Defs>
        <ClipPath id="wm-clip">
          <Rect x={0} y={18} width={160} height={82} />
        </ClipPath>
        <Mask id="wm-mask" maskUnits="userSpaceOnUse" x={0} y={0} width={160} height={120}>
          <Polyline points={W} fill="none" stroke="#fff" strokeWidth={15} strokeLinejoin="miter" strokeMiterlimit={10} />
          <Polyline points={W} translateX={-3.6} fill="none" stroke="#000" strokeWidth={2.4} strokeLinejoin="miter" strokeMiterlimit={10} />
          {/* Keep the W out of the turbo housing. */}
          <Circle cx={117} cy={36} r={13} fill="#000" />
        </Mask>
      </Defs>
      <G clipPath="url(#wm-clip)">
        <Rect x={0} y={0} width={160} height={120} fill={fg} mask="url(#wm-mask)" />
      </G>
      <Circle cx={117} cy={36} r={16.5} fill="none" stroke={fg} strokeWidth={7} />
      <Path d="M117 19.5 H146" stroke={fg} strokeWidth={6} />
      <Path d="M147 13.5 V25.5" stroke={fg} strokeWidth={3.6} strokeLinecap="round" />
      <G x={117} y={36}>
        {BLADES.map((a) => (
          <Path key={a} d="M0 -3.6 Q4.6 -4.6 4.6 -9.6" rotation={a} stroke={turbine} strokeWidth={2} strokeLinecap="round" fill="none" />
        ))}
        <Circle r={2.4} fill={turbine} />
      </G>
      <G stroke={fg} strokeWidth={4.2} strokeLinecap="round">
        <Path d="M108 64 H136" />
        <Path d="M103 78 H146" />
        <Path d="M98 92 H128" />
      </G>
    </Svg>
  );
}
