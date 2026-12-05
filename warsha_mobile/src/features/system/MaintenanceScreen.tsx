/**
 * Shown when /Config reports maintenance. A plain message with one next step
 * (try again), no apology: raised wrench tile, title, the server's message.
 */
import type { ReactNode } from 'react';
import { View } from 'react-native';
import { useTranslation } from 'react-i18next';
import { AppButton, Icon, Screen, Text, type AppIcon } from '@/components/ui';
import { ArrowClockwise, Wrench } from '@/components/ui/icons';
import { useTheme } from '@/theme/ThemeProvider';
import { raised } from '@/theme/elevation';

export function MaintenanceScreen({ message, onRetry }: { message?: string | null; onRetry: () => void }) {
  const { t } = useTranslation();
  return (
    <Screen showBack={false} padding={20}>
      <StatusMessage icon={Wrench} title={t('maintenanceTitle')} body={message || t('maintenanceDefault')}>
        <AppButton variant="outline" icon={ArrowClockwise} text={t('tryAgain')} onPress={onRetry} />
      </StatusMessage>
    </Screen>
  );
}

/** Centred full-screen message: raised icon tile, title, body, then the action. */
export function StatusMessage({ icon, title, body, children }: { icon: AppIcon; title: string; body: string; children?: ReactNode }) {
  const { colors, scheme } = useTheme();
  return (
    <View className="flex-1 items-center justify-center" style={{ paddingHorizontal: 4, paddingBottom: 40 }}>
      <View style={[{ width: 76, height: 76, borderRadius: 24, backgroundColor: colors.card, alignItems: 'center', justifyContent: 'center' }, raised(scheme)]}>
        <Icon icon={icon} size={34} color={colors.textPrimary} />
      </View>
      <Text accessibilityRole="header" variant="title" style={{ textAlign: 'center', marginTop: 24 }}>
        {title}
      </Text>
      <Text variant="body" style={{ color: colors.textSecondary, textAlign: 'center', marginTop: 10, fontSize: 17, lineHeight: 26 }}>
        {body}
      </Text>
      {children ? <View style={{ alignSelf: 'stretch', marginTop: 28 }}>{children}</View> : null}
    </View>
  );
}
