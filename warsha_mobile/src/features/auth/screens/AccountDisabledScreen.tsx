/**
 * Shown when sign-in is refused because the account is disabled. Same layout
 * as maintenance: lock tile, what happened, and one next step (email support).
 */
import { Linking } from 'react-native';
import { useTranslation } from 'react-i18next';
import { AppButton, Screen } from '@/components/ui';
import { Envelope, Lock } from '@/components/ui/icons';
import { StatusMessage } from '@/features/system/MaintenanceScreen';

export const SUPPORT_EMAIL = 'support@warsha.app';

export function AccountDisabledScreen() {
  const { t } = useTranslation();

  const emailSupport = () => {
    const subject = encodeURIComponent(t('accountDisabledMailSubject'));
    void Linking.openURL(`mailto:${SUPPORT_EMAIL}?subject=${subject}`).catch(() => undefined);
  };

  return (
    <Screen title={t('accountDisabledTitle')} padding={20}>
      <StatusMessage icon={Lock} title={t('accountDisabledHeading')} body={t('accountDisabledBody')}>
        <AppButton icon={Envelope} text={t('emailSupport')} onPress={emailSupport} />
      </StatusMessage>
    </Screen>
  );
}
