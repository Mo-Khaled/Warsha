/**
 * Port of otp_verification_screen.dart, extended for admin sign-in codes
 * (purpose 'login' -> /Auth/verify-login-otp).
 *
 * One hidden input drives six boxes, so the OS one-time-code autofill and
 * pasting a whole code both work.
 */
import { useEffect, useRef, useState } from 'react';
import { BackHandler, Pressable, TextInput, View, type TextInputInstance } from 'react-native';
import { useTranslation } from 'react-i18next';
import { useMutation } from '@tanstack/react-query';
import { MaterialIcons } from '@expo/vector-icons';
import { AppButton, PressScale, Screen, Text, toast } from '@/components/ui';
import { errorMessage } from '@/lib/errors';
import { useAuthStore } from '@/stores/auth';
import { normalizeOtp, OTP_LENGTH } from '../otp';
import { useTheme } from '@/theme/ThemeProvider';
import { withAlpha } from '@/theme/color';

const CODE_LENGTH = OTP_LENGTH;
const RESEND_SECONDS = 60;

export function VerifyOtpScreen() {
  const { t } = useTranslation();
  const { colors } = useTheme();
  const otp = useAuthStore((s) => s.otp);
  const verifyOtp = useAuthStore((s) => s.verifyOtp);
  const resendOtp = useAuthStore((s) => s.resendOtp);
  const cancel = useAuthStore((s) => s.cancelVerification);
  const inputRef = useRef<TextInputInstance>(null);
  const [code, setCode] = useState('');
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

  return (
    <Screen onBack={() => void cancel()} scroll padding={24}>
      <View className="items-center" style={{ paddingTop: 24 }}>
        <View
          style={{
            width: 72,
            height: 72,
            borderRadius: 36,
            backgroundColor: withAlpha(colors.glowBlue, 0.13),
            borderWidth: 1.5,
            borderColor: withAlpha(colors.glowBlue, 0.35),
            alignItems: 'center',
            justifyContent: 'center',
          }}
        >
          <MaterialIcons name={isLogin ? 'verified-user' : 'mark-email-read'} size={32} color={colors.glowBlue} />
        </View>

        <Text weight={800} style={{ fontSize: 26, letterSpacing: -0.5, marginTop: 28, textAlign: 'center' }}>
          {isLogin ? t('loginOtpTitle') : t('verifyYourEmail')}
        </Text>
        <Text style={{ color: colors.textMuted, textAlign: 'center', marginTop: 14 }}>
          {isLogin ? t('loginOtpSentTo') : t('otpSentTo')}
        </Text>
        {otp?.email ? (
          <View
            style={{
              marginTop: 6,
              paddingHorizontal: 14,
              paddingVertical: 6,
              borderRadius: 999,
              borderWidth: 1,
              borderColor: colors.border,
              backgroundColor: colors.card,
            }}
          >
            <Text weight={600} style={{ fontFamily: 'Inter_600SemiBold' }}>
              {otp.email}
            </Text>
          </View>
        ) : null}
        <Text style={{ color: colors.textTertiary, fontSize: 12, marginTop: 8 }}>{t('otpExpiryHint')}</Text>

        <Pressable
          onPress={() => inputRef.current?.focus()}
          accessibilityLabel={t('verificationCode')}
          style={{ flexDirection: 'row', direction: 'ltr', gap: 10, marginTop: 40 }}
        >
          {Array.from({ length: CODE_LENGTH }, (_, i) => {
            const digit = code[i];
            const filled = digit != null;
            return (
              <View
                key={i}
                style={{
                  width: 48,
                  height: 58,
                  borderRadius: 14,
                  alignItems: 'center',
                  justifyContent: 'center',
                  backgroundColor: filled ? withAlpha(colors.glowBlue, 0.08) : colors.card,
                  borderWidth: complete || filled ? 2 : 1.5,
                  borderColor: complete ? colors.success : filled ? withAlpha(colors.glowBlue, 0.7) : colors.border,
                }}
              >
                <Text weight={800} style={{ fontSize: 20, fontFamily: 'Inter_800ExtraBold' }}>
                  {digit ?? ''}
                </Text>
              </View>
            );
          })}
          <TextInput
            ref={inputRef}
            value={code}
            onChangeText={(v) => setCode(normalizeOtp(v))}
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

        <View style={{ marginTop: 40, alignSelf: 'stretch' }}>
          <AppButton text={t('verify')} loading={verify.isPending} disabled={!complete} onPress={() => verify.mutate()} />
        </View>

        <View style={{ marginTop: 28 }}>
          {isLogin ? (
            <Text style={{ color: colors.textMuted, textAlign: 'center' }}>{t('loginOtpResendHint')}</Text>
          ) : countdown > 0 ? (
            <Text style={{ color: colors.textMuted }}>{t('resendIn', { seconds: String(countdown).padStart(2, '0') })}</Text>
          ) : (
            <View className="flex-row items-center">
              <Text style={{ color: colors.textMuted }}>{t('didntGetCode')} </Text>
              <PressScale haptic={false} disabled={resend.isPending} onPress={() => resend.mutate()} style={{ padding: 6 }}>
                <Text weight={700} style={{ color: colors.glowBlue }}>
                  {t('resend')}
                </Text>
              </PressScale>
            </View>
          )}
        </View>

        <View className="flex-row items-center" style={{ gap: 6, marginTop: 24 }}>
          <MaterialIcons name="info-outline" size={14} color={colors.textTertiary} />
          <Text style={{ color: colors.textTertiary, fontSize: 12 }}>{t('checkSpam')}</Text>
        </View>
      </View>
    </Screen>
  );
}
