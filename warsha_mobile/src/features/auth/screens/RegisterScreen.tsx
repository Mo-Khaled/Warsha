/**
 * Create an account. Plain fields with Phosphor icons, the password rules as
 * a checklist card while the password is focused, the role picked from two
 * raised cards, and the submit button in the floating bottom panel.
 */
import { useRef, useState } from 'react';
import { View, type TextInputInstance } from 'react-native';
import { router } from 'expo-router';
import { useTranslation } from 'react-i18next';
import { useMutation } from '@tanstack/react-query';
import Animated, { useAnimatedStyle, useSharedValue, withSequence, withTiming } from 'react-native-reanimated';
import { ApiErrorCode, isApiError } from '@warsha/api';
import { AppButton, AppTextField, BottomActionBar, Icon, PressScale, Screen, Text, toast, type AppIcon } from '@/components/ui';
import { Check, Envelope, Phone, Translate, User, Wrench } from '@/components/ui/icons';
import { errorMessage } from '@/lib/errors';
import { haptics } from '@/lib/haptics';
import { useAuthStore, UserRole } from '@/stores/auth';
import { useTheme } from '@/theme/ThemeProvider';
import { raised } from '@/theme/elevation';
import { PasswordField } from '../components/PasswordField';
import { PasswordStrength } from '../components/PasswordStrength';
import { isValidEgyptianMobile, normalizePhone, validatePassword } from '../password';
import { GoogleButton, useGoogleLogin } from '../components/GoogleButton';
import { googleSignInAvailable } from '@/lib/googleSignIn';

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
  const google = useGoogleLogin(role);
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

  return (
    <Screen
      title={t('register')}
      scroll
      padding={20}
      footer={
        <BottomActionBar>
          <AppButton text={t('register')} loading={mutation.isPending} disabled={phoneUnchangedAfterReject} onPress={submit} />
        </BottomActionBar>
      }
    >
      <Animated.View style={[{ gap: 16 }, shakeStyle]}>
        <AppTextField
          label={t('fullName')}
          value={form.fullName}
          onChangeText={set('fullName')}
          error={errors.fullName}
          autoComplete="name"
          returnKeyType="next"
          onSubmitEditing={() => emailRef.current?.focus()}
          icon={User}
        />
        <View style={{ gap: 6 }}>
          <AppTextField
            label={t('fullNameArabic')}
            value={form.nameAr}
            onChangeText={set('nameAr')}
            returnKeyType="next"
            onSubmitEditing={() => emailRef.current?.focus()}
            icon={Translate}
          />
          <Text variant="caption" style={{ color: colors.textTertiary }}>{t('fullNameArabicHint')}</Text>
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
          icon={Envelope}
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
          icon={Phone}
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

        <Text variant="subhead" weight={600} style={{ color: colors.textSecondary, marginTop: 4 }}>
          {t('registerAs')}
        </Text>
        <View accessibilityRole="radiogroup" className="flex-row" style={{ gap: 12, marginTop: -8 }}>
          <RoleCard icon={User} label={t('customer')} selected={role === UserRole.Customer} onPress={() => setRole(UserRole.Customer)} />
          <RoleCard
            icon={Wrench}
            label={t('workshopOwner')}
            selected={role === UserRole.WorkshopOwner}
            onPress={() => setRole(UserRole.WorkshopOwner)}
          />
        </View>

        {googleSignInAvailable ? (
          <View style={{ gap: 8, marginTop: 4 }}>
            <GoogleButton onPress={() => google.mutate()} loading={google.isPending} disabled={mutation.isPending} />
            <Text style={{ color: colors.textTertiary, fontSize: 13, textAlign: 'center' }}>{t('googleSignUpAs')}</Text>
          </View>
        ) : null}

        <View className="flex-row items-center justify-center" style={{ gap: 6 }}>
          <Text style={{ color: colors.textSecondary, fontSize: 15 }}>{t('alreadyHaveAccount')}</Text>
          <PressScale haptic={false} accessibilityRole="link" onPress={() => router.dismissTo('/login')} style={{ paddingVertical: 8 }}>
            <Text weight={700} style={{ fontSize: 15, textDecorationLine: 'underline' }}>
              {t('login')}
            </Text>
          </PressScale>
        </View>
      </Animated.View>
    </Screen>
  );
}

/** Same language as the language cards: raised, bold border and a filled check when picked. */
function RoleCard({ icon, label, selected, onPress }: { icon: AppIcon; label: string; selected: boolean; onPress: () => void }) {
  const { colors, scheme } = useTheme();
  return (
    <PressScale profile="card" onPress={onPress} style={{ flex: 1 }} accessibilityRole="radio" accessibilityState={{ checked: selected }} accessibilityLabel={label}>
      <View
        style={[
          { minHeight: 104, padding: 14, borderRadius: 22, backgroundColor: colors.card, justifyContent: 'space-between' },
          raised(scheme),
          { borderWidth: 2, borderColor: selected ? colors.textPrimary : 'transparent' },
        ]}
      >
        <View className="flex-row items-center" style={{ justifyContent: 'space-between' }}>
          <View style={{ width: 40, height: 40, borderRadius: 13, backgroundColor: colors.cardHighlight, alignItems: 'center', justifyContent: 'center' }}>
            <Icon icon={icon} size={21} color={colors.textPrimary} weight={selected ? 'fill' : 'regular'} />
          </View>
          {selected ? (
            <View style={{ width: 24, height: 24, borderRadius: 12, backgroundColor: colors.primary, alignItems: 'center', justifyContent: 'center' }}>
              <Icon icon={Check} size={14} color={colors.onPrimary} weight="bold" />
            </View>
          ) : (
            <View style={{ width: 24, height: 24, borderRadius: 12, borderWidth: 2, borderColor: colors.textTertiary }} />
          )}
        </View>
        <Text weight={selected ? 700 : 500} style={{ fontSize: 16, marginTop: 12, color: selected ? colors.textPrimary : colors.textSecondary }}>
          {label}
        </Text>
      </View>
    </PressScale>
  );
}
