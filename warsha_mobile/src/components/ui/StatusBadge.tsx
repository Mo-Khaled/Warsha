/** Port of warsha_app/lib/core/widgets/status_badge.dart. */
import { View } from 'react-native';
import { useTranslation } from 'react-i18next';
import { useTheme } from '@/theme/ThemeProvider';
import { withAlpha } from '@/theme/color';
import type { ColorToken } from '@/theme/tokens';
import { Text } from './Text';

const LABEL_KEYS: Record<string, string> = {
  PENDING: 'pending',
  WAITING: 'waiting',
  CONFIRMED: 'confirmed',
  APPROVED: 'approved',
  CANCELLED: 'cancelled',
  REJECTED: 'rejected',
  COMPLETED: 'completed',
  IN_PROGRESS: 'inProgress',
  SUSPENDED: 'suspended',
};

export function statusColor(status: string, colors: Record<ColorToken, string>): string {
  switch (status.toUpperCase()) {
    case 'PENDING':
    case 'WAITING':
      return colors.statusPending;
    case 'CONFIRMED':
    case 'APPROVED':
      return colors.statusConfirmed;
    case 'CANCELLED':
      return colors.statusCancelled;
    case 'REJECTED':
      return colors.statusRejected;
    case 'COMPLETED':
      return colors.statusCompleted;
    case 'IN_PROGRESS':
      return colors.statusInProgress;
    case 'SUSPENDED':
      return colors.error;
    default:
      return colors.textSecondary;
  }
}

export function useStatusLabel() {
  const { t } = useTranslation();
  return (status: string) => {
    const key = LABEL_KEYS[status.toUpperCase()];
    return key ? t(key) : status;
  };
}

export function StatusBadge({ status }: { status: string }) {
  const { colors } = useTheme();
  const label = useStatusLabel()(status);
  const color = statusColor(status, colors);
  return (
    <View
      accessible
      accessibilityLabel={label}
      style={{ paddingHorizontal: 12, paddingVertical: 4, borderRadius: 20, backgroundColor: withAlpha(color, 0.15), alignSelf: 'flex-start' }}
    >
      <Text weight={600} style={{ color, fontSize: 12 }}>
        {label}
      </Text>
    </View>
  );
}
