import { forwardRef, useState } from 'react';
import type { TextInputInstance } from 'react-native';
import { useTranslation } from 'react-i18next';
import { AppTextField, Icon, PressScale, type AppTextFieldProps } from '@/components/ui';
import { Eye, EyeSlash, Lock } from '@/components/ui/icons';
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
      icon={Lock}
      suffix={
        <PressScale
          haptic={false}
          onPress={() => setHidden((h) => !h)}
          accessibilityRole="button"
          accessibilityLabel={hidden ? t('showPassword') : t('hidePassword')}        >
          <Icon icon={hidden ? EyeSlash : Eye} size={21} color={colors.textTertiary} />
        </PressScale>
      }
      {...props}
    />
  );
});
