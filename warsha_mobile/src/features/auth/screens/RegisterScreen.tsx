/** Port of register_screen.dart. */
import { useRef, useState } from 'react';
import { View, type TextInputInstance } from 'react-native';
import { router } from 'expo-router';
import { useTranslation } from 'react-i18next';
import { useMutation } from '@tanstack/react-query';
import { MaterialIcons } from '@expo/vector-icons';
import Animated, { useAnimatedStyle, useSharedValue, withSequence, withTiming } from 'react-native-reanimated';
import { ApiErrorCode, isApiError } from '@warsha/api';
import { AppButton, AppTextField, PressScale, Screen, Text, toast } from '@/components/ui';
import { errorMessage } from '@/lib/errors';
import { haptics } from '@/lib/haptics';
import { useAuthStore, UserRole } from '@/stores/auth';
import { useTheme } from '@/theme/ThemeProvider';
import { withAlpha } from '@/theme/color';
import { PasswordField } from '../components/PasswordField';
import { PasswordStrength } from '../components/PasswordStrength';
import { isValidEgyptianMobile, normalizePhone, validatePassword } from '../password';

type Role = typeof UserRole.Customer | typeof UserRole.WorkshopOwner;
type Field = 'fullName' | 'email' | 'phone' | 'password' | 'confirm';

const isEmailConflictMessage = (msg: string) => {
  const m = msg.toLowerCase();
  return m.includes('email') && ['already', 'taken', 'exist', 'use', 'duplicate'].some((w) => m.includes(w));
};

export function RegisterScreen() {
  const { t } = useTranslation();
  const { colors } = useTheme();
  const register = useAuthStore((s) => s.register);

  const [form, setForm] = useState({ fullName: '', nameAr: '', email: '', phone: '', password: '', confirm: '' });
  const [role, setRole] = useState<Role>(UserRole.Customer);
  const [errors, setErrors] = useState<Partial<Record<Field, string>>>({});
  const [rejectedPhone, setRejectedPhone] = useState<string | null>(null);
  const [passwordFocused, setPasswordFocused] = useState(false);

  const emailRef = useRef<TextInputInstance>(null);
  const phoneRef = useRef<TextInputInstance>(null);
  const passwordRef = useRef<TextInputInstance>(null);
  const confirmRef = useRef<TextInputInstance>(null);

  const shake = useSharedValue(0);
  const shakeStyle = useAnimatedStyle(() => ({ transform: [{ translateX: shake.value }] }));
  const shakeForm = () => {
    haptics.medium();
    shake.set(withSequence(
      ...[10, -10, 7, -7, 3, 0].map((x) => withTiming(x, { duration: 70 })),
    ));
  };

  const set = (key: keyof typeof form) => (value: string) => {
    setForm((f) => ({ ...f, [key]: value }));
    if (key === 'phone') {
      // Keep the "already used" error only while the number is unchanged.
      if (rejectedPhone != null && normalizePhone(value) !== rejectedPhone) {
        setRejectedPhone(null);
        setErrors((e) => ({ ...e, phone: undefined }));
      }
    } else if (key in errors) {
      setErrors((e) => ({ ...e, [key]: undefined }));
    }
  };

  const phoneUnchangedAfterReject = rejectedPhone != null && normalizePhone(form.phone) === rejectedPhone;

  const mutation = useMutation({
    mutationFn: () =>
      register({
        fullName: form.fullName.trim(),
        nameAr: form.nameAr.trim() || null,
        email: form.email.trim(),
        phone: form.phone.trim(),
        password: form.password.trim(),
        role,
      }),
    // On success the store moves to otpRequired and the guard opens /verify-otp.
    onError: (e) => {
      if (isApiError(e) && e.is(ApiErrorCode.PhoneAlreadyExists)) {
        setRejectedPhone(normalizePhone(form.phone));
        setErrors((x) => ({ ...x, phone: t('phoneAlreadyUsed') }));
        return;
      }
      if (isApiError(e) && e.is(ApiErrorCode.EmailAlreadyExists)) {
        setErrors((x) => ({ ...x, email: t('emailAlreadyUsed') }));
        return;
      }
      const message = errorMessage(e, t);
      if (isEmailConflictMessage(message)) setErrors((x) => ({ ...x, email: message }));
      else toast.error(message);
    },
  });

  const validate = (): Partial<Record<Field, string>> => {
    const e: Partial<Record<Field, string>> = {};
    if (!form.fullName.trim()) e.fullName = t('fullName');
    if (!form.email.trim()) e.email = t('email');
    if (!form.phone.trim()) e.phone = t('phoneRequired');
    else if (!isValidEgyptianMobile(form.phone)) e.phone = t('phoneInvalidEgypt');
    const pw = validatePassword(form.password, t);
    if (pw) e.password = pw;
    if (!form.confirm) e.confirm = t('required');
    else if (form.confirm.trim() !== form.password.trim()) e.confirm = t('passwordsDoNotMatch');
    return e;
  };

  const submit = () => {
    if (phoneUnchangedAfterReject) return;
    const e = validate();
    setErrors(e);
    if (Object.values(e).some(Boolean)) {
      shakeForm();
      return;
    }
    mutation.mutate();
  };

  const icon = (name: keyof typeof MaterialIcons.glyphMap) => <MaterialIcons name={name} size={22} color={colors.textSecondary} />;

  return (
    <Screen title={t('register')} scroll padding={24}>
      <Animated.View style={[{ gap: 16 }, shakeStyle]}>
        <AppTextField
          label={t('fullName')}
          value={form.fullName}
          onChangeText={set('fullName')}
          error={errors.fullName}
          autoComplete="name"
          returnKeyType="next"
          onSubmitEditing={() => emailRef.current?.focus()}
          prefix={icon('person-outline')}
        />
        <View style={{ gap: 6 }}>
          <AppTextField
            label={t('fullNameArabic')}
            value={form.nameAr}
            onChangeText={set('nameAr')}
            returnKeyType="next"
            onSubmitEditing={() => emailRef.current?.focus()}
            prefix={icon('language')}
          />
          <Text style={{ fontSize: 12, color: colors.textTertiary, paddingHorizontal: 4 }}>{t('fullNameArabicHint')}</Text>
        </View>
        <AppTextField
          ref={emailRef}
          label={t('email')}
          value={form.email}
          onChangeText={set('email')}
          error={errors.email}
          keyboardType="email-address"
          autoCapitalize="none"
          autoCorrect={false}
          autoComplete="email"
          returnKeyType="next"
          onSubmitEditing={() => phoneRef.current?.focus()}
          prefix={icon('mail-outline')}
        />
        <AppTextField
          ref={phoneRef}
          label={t('phone')}
          value={form.phone}
          onChangeText={set('phone')}
          error={errors.phone}
          keyboardType="phone-pad"
          autoComplete="tel"
          returnKeyType="next"
          onSubmitEditing={() => passwordRef.current?.focus()}
          prefix={icon('phone')}
        />
        <View>
          <PasswordField
            ref={passwordRef}
            label={t('password')}
            value={form.password}
            onChangeText={set('password')}
            error={errors.password}
            autoComplete="new-password"
            textContentType="newPassword"
            returnKeyType="next"
            onFocus={() => setPasswordFocused(true)}
            onBlur={() => setPasswordFocused(false)}
            onSubmitEditing={() => confirmRef.current?.focus()}
          />
          <PasswordStrength password={form.password} visible={passwordFocused} />
        </View>
        <PasswordField
          ref={confirmRef}
          label={t('confirmPassword')}
          value={form.confirm}
          onChangeText={set('confirm')}
          error={errors.confirm}
          autoComplete="new-password"
          textContentType="newPassword"
          returnKeyType="done"
          onSubmitEditing={submit}
        />

        <Text weight={600} style={{ fontSize: 15, marginTop: 8 }}>
          {t('registerAs')}
        </Text>
        <View className="flex-row" style={{ gap: 12 }}>
          <RoleCard icon="person" label={t('customer')} selected={role === UserRole.Customer} onPress={() => setRole(UserRole.Customer)} />
          <RoleCard
            icon="build"
            label={t('workshopOwner')}
            selected={role === UserRole.WorkshopOwner}
            onPress={() => setRole(UserRole.WorkshopOwner)}
          />
        </View>

        <View style={{ marginTop: 8 }}>
          <AppButton text={t('register')} loading={mutation.isPending} disabled={phoneUnchangedAfterReject} onPress={submit} />
        </View>
        <View className="flex-row items-center justify-center">
          <Text style={{ color: colors.textMuted }}>{t('alreadyHaveAccount')}</Text>
          <PressScale haptic={false} onPress={() => router.dismissTo('/login')} style={{ padding: 8 }}>
            <Text weight={700} style={{ color: colors.glowBlue }}>
              {t('login')}
            </Text>
          </PressScale>
        </View>
      </Animated.View>
    </Screen>
  );
}

function RoleCard({
  icon,
  label,
  selected,
  onPress,
}: {
  icon: keyof typeof MaterialIcons.glyphMap;
  label: string;
  selected: boolean;
  onPress: () => void;
}) {
  const { colors } = useTheme();
  return (
    <PressScale
      onPress={onPress}
      style={{ flex: 1 }}
      accessibilityRole="radio"
      accessibilityState={{ selected }}
      accessibilityLabel={label}
    >
      <View
        style={{
          paddingVertical: 18,
          borderRadius: 16,
          alignItems: 'center',
          backgroundColor: selected ? withAlpha(colors.glowBlue, 0.15) : colors.card,
          borderWidth: selected ? 1.5 : 1,
          borderColor: selected ? colors.glowBlue : colors.border,
        }}
      >
        <MaterialIcons name={icon} size={28} color={selected ? colors.glowBlue : colors.textTertiary} />
        <Text weight={selected ? 700 : 500} style={{ fontSize: 13, marginTop: 8, color: selected ? colors.textPrimary : colors.textMuted }}>
          {label}
        </Text>
      </View>
    </PressScale>
  );
}
