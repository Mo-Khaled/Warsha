/**
 * Labelled text input with error text. Port of
 * warsha_app/lib/core/widgets/app_text_field.dart (Material outlined style:
 * 12px radius, 2px primary border when focused, red border on error).
 */
import { forwardRef, useState, type ReactNode } from 'react';
import { TextInput, View, type TextInputInstance, type TextInputProps } from 'react-native';
import { useTranslation } from 'react-i18next';
import { useTheme } from '@/theme/ThemeProvider';
import { fontFamily } from '@/theme/fonts';
import { MAX_FONT_SCALE, Text } from './Text';

export interface AppTextFieldProps extends TextInputProps {
  label?: string;
  error?: string;
  prefix?: ReactNode;
  suffix?: ReactNode;
}

export const AppTextField = forwardRef<TextInputInstance, AppTextFieldProps>(function AppTextField(
  { label, error, prefix, suffix, editable = true, multiline, style, onFocus, onBlur, ...rest },
  ref,
) {
  const { colors } = useTheme();
  const { i18n } = useTranslation();
  const [focused, setFocused] = useState(false);
  const muted = editable === false;

  const borderColor = error ? colors.error : focused ? colors.primary : colors.border;

  return (
    <View className="gap-1.5">
      {label ? (
        <Text variant="labelLarge" style={{ color: muted ? colors.textDisabled : colors.textSecondary }}>
          {label}
        </Text>
      ) : null}
      <View
        style={{
          flexDirection: 'row',
          alignItems: multiline ? 'flex-start' : 'center',
          borderRadius: 12,
          borderWidth: focused && !error ? 2 : 1,
          borderColor,
          backgroundColor: muted ? colors.background : colors.card,
          paddingHorizontal: focused && !error ? 15 : 16,
          minHeight: 52,
          gap: 10,
        }}
      >
        {prefix}
        <TextInput
          ref={ref}
          editable={editable}
          multiline={multiline}
          placeholderTextColor={colors.textTertiary}
          selectionColor={colors.primary}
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
              fontSize: 15,
              fontFamily: fontFamily(i18n.language, i18n.language === 'ar' ? 500 : 400),
              color: muted ? colors.textDisabled : colors.textPrimary,
            },
            style,
          ]}
          {...rest}
        />
        {suffix}
      </View>
      {error ? (
        <Text variant="labelSmall" style={{ color: colors.error }}>
          {error}
        </Text>
      ) : null}
    </View>
  );
});
