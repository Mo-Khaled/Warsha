/** Primary/outlined button. Port of warsha_app/lib/core/widgets/app_button.dart. */
import { View } from 'react-native';
import { MaterialIcons } from '@expo/vector-icons';
import { useTheme } from '@/theme/ThemeProvider';
import { PressScale } from './PressScale';
import { Text } from './Text';
import { TireLoadingIndicator } from './TireLoadingIndicator';

export interface AppButtonProps {
  text: string;
  onPress?: () => void;
  loading?: boolean;
  outlined?: boolean;
  disabled?: boolean;
  icon?: keyof typeof MaterialIcons.glyphMap;
  backgroundColor?: string;
  foregroundColor?: string;
  testID?: string;
}

export function AppButton({
  text,
  onPress,
  loading = false,
  outlined = false,
  disabled = false,
  icon,
  backgroundColor,
  foregroundColor,
  testID,
}: AppButtonProps) {
  const { colors } = useTheme();
  const enabled = !loading && !disabled && !!onPress;
  const fg = foregroundColor ?? (outlined ? colors.primary : '#FFFFFF');
  const bg = outlined ? 'transparent' : (backgroundColor ?? colors.primary);

  return (
    <PressScale
      onPress={onPress}
      disabled={!enabled}
      haptic={enabled}
      testID={testID}
      accessibilityState={{ disabled: !enabled, busy: loading }}
      accessibilityLabel={text}
      style={{
        minHeight: 52,
        borderRadius: 12,
        backgroundColor: bg,
        borderWidth: outlined ? 1 : 0,
        borderColor: colors.primary,
        opacity: enabled || loading ? 1 : 0.5,
        alignItems: 'center',
        justifyContent: 'center',
        paddingHorizontal: 16,
      }}
    >
      {loading ? (
        <TireLoadingIndicator size={22} color={fg} />
      ) : (
        <View className="flex-row items-center justify-center gap-2">
          {icon ? <MaterialIcons name={icon} size={20} color={fg} /> : null}
          <Text variant="labelLarge" style={{ fontSize: 16, color: fg }}>
            {text}
          </Text>
        </View>
      )}
    </PressScale>
  );
}
