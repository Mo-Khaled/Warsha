import { forwardRef, useState } from 'react';
import type { TextInputInstance } from 'react-native';
import { MaterialIcons } from '@expo/vector-icons';
import { useTranslation } from 'react-i18next';
import { AppTextField, PressScale, type AppTextFieldProps } from '@/components/ui';
import { useTheme } from '@/theme/ThemeProvider';

/** Password input with lock icon and show/hide toggle. */
export const PasswordField = forwardRef<TextInputInstance, AppTextFieldProps>(function PasswordField(props, ref) {
  const { colors } = useTheme();
  const { t } = useTranslation();
  const [hidden, setHidden] = useState(true);
  return (
    <AppTextField
      ref={ref}
      secureTextEntry={hidden}
      autoCapitalize="none"
      autoCorrect={false}
      prefix={<MaterialIcons name="lock-outline" size={22} color={colors.textSecondary} />}
      suffix={
        <PressScale
          haptic={false}
          onPress={() => setHidden((h) => !h)}
          accessibilityLabel={hidden ? t('showPassword') : t('hidePassword')}
        >
          <MaterialIcons name={hidden ? 'visibility-off' : 'visibility'} size={22} color={colors.textTertiary} />
        </PressScale>
      }
      {...props}
    />
  );
});
