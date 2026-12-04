/**
 * Pill button (identity: 50px tall, radius 25; owner screens use size "large",
 * 58px). One action colour: primary is black in light mode, white in dark.
 */
import { ActivityIndicator, View, type StyleProp, type ViewStyle } from 'react-native';
import { useTheme } from '@/theme/ThemeProvider';
import { Icon, type AppIcon } from './Icon';
import { PressScale } from './PressScale';
import { Text } from './Text';

export type ButtonVariant = 'primary' | 'neutral' | 'outline' | 'destructive';
export type ButtonSize = 'small' | 'default' | 'large';

const HEIGHT: Record<ButtonSize, number> = { small: 40, default: 50, large: 58 };

export interface AppButtonProps {
  text: string;
  onPress?: () => void;
  variant?: ButtonVariant;
  size?: ButtonSize;
  loading?: boolean;
  disabled?: boolean;
  icon?: AppIcon;
  /** Legacy: same as variant="outline". */
  outlined?: boolean;
  /** Legacy colour overrides from pre-redesign screens. */
  backgroundColor?: string;
  foregroundColor?: string;
  style?: StyleProp<ViewStyle>;
  testID?: string;
}

export function AppButton({
  text,
  onPress,
  variant: variantProp,
  size = 'default',
  loading = false,
  disabled = false,
  icon,
  outlined = false,
  backgroundColor,
  foregroundColor,
  style,
  testID,
}: AppButtonProps) {
  const { colors } = useTheme();
  const variant: ButtonVariant = variantProp ?? (outlined ? 'outline' : 'primary');
  const enabled = !loading && !disabled && !!onPress;
  const inactive = disabled && !loading;

  const look = {
    primary: { bg: colors.primary, fg: colors.onPrimary, border: 'transparent' },
    neutral: { bg: colors.cardHighlight, fg: colors.textPrimary, border: 'transparent' },
    outline: { bg: 'transparent', fg: colors.textPrimary, border: colors.textPrimary },
    destructive: { bg: 'transparent', fg: colors.error, border: colors.error },
  }[variant];

  const filled = variant === 'primary' || variant === 'neutral';
  const bg = inactive ? (filled ? colors.cardHighlight : 'transparent') : (backgroundColor ?? look.bg);
  const fg = inactive ? colors.textMuted : (foregroundColor ?? look.fg);
  const border = inactive ? colors.divider : look.border;
  const height = HEIGHT[size];

  return (
    <PressScale
      onPress={onPress}
      disabled={!enabled}
      haptic={enabled}
      testID={testID}
      accessibilityState={{ disabled: !enabled, busy: loading }}
      accessibilityLabel={text}
      style={[
        {
          minHeight: height,
          borderRadius: height / 2,
          backgroundColor: bg,
          borderWidth: filled ? 0 : 1,
          borderColor: border,
          alignItems: 'center',
          justifyContent: 'center',
          paddingHorizontal: size === 'small' ? 16 : 20,
        },
        style,
      ]}
    >
      {loading ? (
        <ActivityIndicator color={fg} />
      ) : (
        <View className="flex-row items-center justify-center" style={{ gap: 8 }}>
          {icon ? <Icon icon={icon} size={size === 'small' ? 18 : 20} color={fg} weight="bold" /> : null}
          <Text weight={600} style={{ fontSize: size === 'small' ? 15 : 17, color: fg }} numberOfLines={1}>
            {text}
          </Text>
        </View>
      )}
    </PressScale>
  );
}
