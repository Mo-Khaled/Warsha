/**
 * Enter the six-digit code (email verification, or admin sign-in via
 * purpose 'login' -> /Auth/verify-login-otp). Start-aligned icon tile and
 * title; the box the next digit goes into is outlined; all six turn green
 * when complete. Confirm sits in the floating bottom panel.
 *
 * One hidden input drives six boxes, so the OS one-time-code autofill and
 * pasting a whole code both work.
 */
import { useEffect, useRef, useState } from 'react';
import { BackHandler, Pressable, TextInput, View, type TextInputInstance } from 'react-native';
import { useTranslation } from 'react-i18next';
import { useMutation } from '@tanstack/react-query';
import { AppButton, BottomActionBar, Icon, PressScale, Screen, Text, toast } from '@/components/ui';
import { EnvelopeOpen, Info, ShieldCheck } from '@/components/ui/icons';
import { localizeDigits } from '@/lib/locale';
import { errorMessage } from '@/lib/errors';
import { useAuthStore } from '@/stores/auth';
import { normalizeOtp, OTP_LENGTH } from '../otp';
import { useTheme } from '@/theme/ThemeProvider';
import { raised } from '@/theme/elevation';

const CODE_LENGTH = OTP_LENGTH;
const RESEND_SECONDS = 60;

export function VerifyOtpScreen() {
  const { t } = useTranslation();
  const { colors, scheme } = useTheme();
  const otp = useAuthStore((s) => s.otp);
  const verifyOtp = useAuthStore((s) => s.verifyOtp);
  const resendOtp = useAuthStore((s) => s.resendOtp);
  const cancel = useAuthStore((s) => s.cancelVerification);
  const inputRef = useRef<TextInputInstance>(null);
  const [code, setCode] = useState('');
  const [focused, setFocused] = useState(false);
  const [countdown, setCountdown] = useState(RESEND_SECONDS);
  const isLogin = otp?.purpose === 'login';

  useEffect(() => {
    if (countdown <= 0) return;
    const timer = setTimeout(() => setCountdown((c) => c - 1), 1000);
    return () => clearTimeout(timer);
  }, [countdown]);

  // Hardware back cancels verification (Flutter: PopScope -> _cancel).
  useEffect(() => {
    const sub = BackHandler.addEventListener('hardwareBackPress', () => {
      void cancel();
      return true;
    });
    return () => sub.remove();
  }, [cancel]);

  const verify = useMutation({
    mutationFn: () => verifyOtp(code),
    onError: (e) => {
      setCode('');
      inputRef.current?.focus();
      toast.error(errorMessage(e, t));
    },
  });

  const resend = useMutation({
    mutationFn: resendOtp,
    onSuccess: () => {
      setCountdown(RESEND_SECONDS);
      toast.success(t('otpResentSuccess'));
    },
    onError: (e) => toast.error(errorMessage(e, t)),
  });

  const complete = code.length === CODE_LENGTH;

  // The box the next digit goes into; outlined while the input has focus.
  const active = focused && !complete ? code.length : -1;

  return (
    <Screen
      onBack={() => void cancel()}
      scroll
      padding={20}
      footer={
        <BottomActionBar>
          <AppButton text={t('verify')} loading={verify.isPending} disabled={!complete} onPress={() => verify.mutate()} />
        </BottomActionBar>
      }
    >
      <View style={{ alignItems: 'flex-start', paddingTop: 12 }}>
        <View style={[{ width: 64, height: 64, borderRadius: 20, backgroundColor: colors.card, alignItems: 'center', justifyContent: 'center' }, raised(scheme)]}>
          <Icon icon={isLogin ? ShieldCheck : EnvelopeOpen} size={30} color={colors.textPrimary} />
        </View>
      </View>

      <Text accessibilityRole="header" variant="title" style={{ fontSize: 32, lineHeight: 42, marginTop: 24 }}>
        {isLogin ? t('loginOtpTitle') : t('verifyYourEmail')}
      </Text>
      <Text variant="body" style={{ color: colors.textSecondary, marginTop: 6 }}>
        {isLogin ? t('loginOtpSentTo') : t('otpSentTo')}
      </Text>
      {otp?.email ? (
        <Text weight={600} style={{ fontSize: 17, marginTop: 2 }}>
          {`\u2066${otp.email}\u2069`}
        </Text>
      ) : null}

      <Pressable
        onPress={() => inputRef.current?.focus()}
        accessibilityLabel={t('verificationCode')}
        style={{ flexDirection: 'row', direction: 'ltr', justifyContent: 'space-between', marginTop: 32 }}
      >
        {Array.from({ length: CODE_LENGTH }, (_, i) => {
          const digit = code[i];
          const current = i === active;
          return (
            <View
              key={i}
              style={[
                { width: 50, height: 60, borderRadius: 14, alignItems: 'center', justifyContent: 'center', backgroundColor: colors.card },
                raised(scheme, 'control'),
                current || complete ? { borderWidth: 2, borderColor: complete ? colors.success : colors.textPrimary } : null,
              ]}
            >
              {digit != null ? (
                <Text weight={700} style={{ fontSize: 24 }}>
                  {localizeDigits(digit)}
                </Text>
              ) : current ? (
                <View style={{ width: 2, height: 24, borderRadius: 1, backgroundColor: colors.textPrimary }} />
              ) : null}
            </View>
          );
        })}
        <TextInput
          ref={inputRef}
          value={code}
          onChangeText={(v) => setCode(normalizeOtp(v))}
          onFocus={() => setFocused(true)}
          onBlur={() => setFocused(false)}
          keyboardType="number-pad"
          textContentType="oneTimeCode"
          autoComplete="one-time-code"
          maxLength={CODE_LENGTH * 2}
          autoFocus
          caretHidden
          style={{ position: 'absolute', opacity: 0, width: '100%', height: '100%' }}
          testID="otp-input"
        />
      </Pressable>

      <View style={{ alignItems: 'center', marginTop: 24, gap: 4 }}>
        {isLogin ? (
          <Text style={{ color: colors.textSecondary, textAlign: 'center', fontSize: 15 }}>{t('loginOtpResendHint')}</Text>
        ) : countdown > 0 ? (
          <Text style={{ color: colors.textSecondary, fontSize: 15 }}>{t('resendIn', { time: `\u2066${localizeDigits(`00:${String(countdown).padStart(2, '0')}`)}\u2069` })}</Text>
        ) : (
          <View className="flex-row items-center" style={{ gap: 6 }}>
            <Text style={{ color: colors.textSecondary, fontSize: 15 }}>{t('didntGetCode')}</Text>
            <PressScale haptic={false} accessibilityRole="button" disabled={resend.isPending} onPress={() => resend.mutate()} style={{ paddingVertical: 8 }}>
              <Text weight={700} style={{ fontSize: 15, textDecorationLine: 'underline' }}>
                {t('resend')}
              </Text>
            </PressScale>
          </View>
        )}
        <Text style={{ color: colors.textTertiary, fontSize: 13, textAlign: 'center' }}>{t('otpExpiryHint')}</Text>
      </View>

      <View className="flex-row items-center" style={{ gap: 8, marginTop: 28, padding: 14, borderRadius: 16, backgroundColor: colors.cardHighlight }}>
        <Icon icon={Info} size={18} color={colors.textSecondary} />
        <Text style={{ flex: 1, color: colors.textSecondary, fontSize: 14 }}>{t('checkSpam')}</Text>
      </View>
    </Screen>
  );
}
