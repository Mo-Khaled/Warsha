/**
 * Labelled text input. Identity: radius 14, card fill, hairline border; the
 * focused field gets a text-primary border, an invalid one a red border and a
 * red helper line with an icon. `prefixText` / `suffixText` draw "+20" or
 * "كم" with a divider; `prefix` / `suffix` take any element.
 */
import { forwardRef, useState, type ReactNode } from 'react';
import { TextInput, View, type TextInputInstance, type TextInputProps } from 'react-native';
import { useTheme } from '@/theme/ThemeProvider';
import { fontFamily } from '@/theme/fonts';
import { Icon, type AppIcon } from './Icon';
import { WarningCircle } from './icons';
import { MAX_FONT_SCALE, Text } from './Text';

export interface AppTextFieldProps extends TextInputProps {
  label?: string;
  error?: string;
  /** Helper text under the field when there is no error. */
  hint?: string;
  /** Leading icon inside the field. */
  icon?: AppIcon;
  prefix?: ReactNode;
  suffix?: ReactNode;
  prefixText?: string;
  suffixText?: string;
}

export const AppTextField = forwardRef<TextInputInstance, AppTextFieldProps>(function AppTextField(
  { label, error, hint, icon, prefix, suffix, prefixText, suffixText, editable = true, multiline, style, onFocus, onBlur, ...rest },
  ref,
) {
  const { colors } = useTheme();
  const [focused, setFocused] = useState(false);
  const muted = editable === false;

  const borderColor = error ? colors.error : focused ? colors.textPrimary : colors.border;
  const affix = (text: string, side: 'start' | 'end') => (
    <View className="flex-row items-center" style={{ gap: 12, alignSelf: 'stretch' }}>
      {side === 'end' ? <View style={{ width: 1, alignSelf: 'stretch', marginVertical: 14, backgroundColor: colors.divider }} /> : null}
      <Text style={{ fontSize: 17, color: colors.textSecondary }}>{text}</Text>
      {side === 'start' ? <View style={{ width: 1, alignSelf: 'stretch', marginVertical: 14, backgroundColor: colors.divider }} /> : null}
    </View>
  );

  return (
    <View style={{ gap: 8 }}>
      {label ? (
        <Text variant="subhead" weight={600} style={{ color: muted ? colors.textMuted : colors.textSecondary }}>
          {label}
        </Text>
      ) : null}
      <View
        style={{
          flexDirection: 'row',
          alignItems: multiline ? 'flex-start' : 'center',
          borderRadius: 14,
          borderWidth: focused || error ? 1.5 : 1,
          borderColor,
          backgroundColor: muted ? colors.cardHighlight : colors.card,
          paddingHorizontal: focused || error ? 15.5 : 16,
          minHeight: multiline ? 112 : 52,
          gap: 12,
        }}
      >
        {icon ? (
          <View style={{ paddingTop: multiline ? 15 : 0 }}>
            <Icon icon={icon} size={20} color={colors.textTertiary} />
          </View>
        ) : null}
        {prefixText ? affix(prefixText, 'start') : null}
        {prefix}
        <TextInput
          ref={ref}
          editable={editable}
          multiline={multiline}
          placeholderTextColor={colors.textTertiary}
          selectionColor={colors.textPrimary}
          cursorColor={colors.textPrimary}
          maxFontSizeMultiplier={MAX_FONT_SCALE}
          accessibilityLabel={label}
          onFocus={(e) => {
            setFocused(true);
            onFocus?.(e);
          }}
          onBlur={(e) => {
            setFocused(false);
            onBlur?.(e);
          }}
          style={[
            {
              flex: 1,
              paddingVertical: 14,
              fontSize: 17,
              fontFamily: fontFamily(400),
              color: muted ? colors.textMuted : colors.textPrimary,
              textAlignVertical: multiline ? 'top' : 'center',
            },
            style,
          ]}
          {...rest}
        />
        {suffix}
        {suffixText ? affix(suffixText, 'end') : null}
      </View>
      {error ? (
        <View className="flex-row items-center" style={{ gap: 6 }} accessibilityLiveRegion="polite">
          <Icon icon={WarningCircle} size={16} color={colors.error} weight="fill" />
          <Text variant="caption" style={{ color: colors.error, flex: 1, fontSize: 13, lineHeight: 18 }}>
            {error}
          </Text>
        </View>
      ) : hint ? (
        <Text variant="caption" style={{ color: colors.textTertiary }}>
          {hint}
        </Text>
      ) : null}
    </View>
  );
});
