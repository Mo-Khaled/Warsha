/**
 * Ports of contact_us_screen.dart, my_tickets_screen.dart and
 * ticket_detail_screen.dart. Shared by every signed-in role.
 */
import { useState } from 'react';
import { ScrollView, View } from 'react-native';
import { router, useLocalSearchParams } from 'expo-router';
import { useTranslation } from 'react-i18next';
import { useMutation } from '@tanstack/react-query';
import { MaterialIcons } from '@expo/vector-icons';
import {
  postSupportTicket,
  postSupportTicketIdResolutionFeedback,
  useGetSupportTicket,
  useGetSupportTicketId,
  type SupportTicketDto,
} from '@warsha/api';
import {
  AppButton,
  AppTextField,
  Card,
  Chip,
  ErrorView,
  LoadingView,
  PressScale,
  QueryList,
  Screen,
  SectionHeader,
  Segmented,
  StatusBadge,
  Text,
  toast,
} from '@/components/ui';
import { errorMessage } from '@/lib/errors';
import { refresh } from '@/lib/refresh';
import { useTheme } from '@/theme/ThemeProvider';
import { formatDate, timeAgo } from '@/features/customer/screens/shared';

const CATEGORIES = [
  ['GENERAL', 'categoryGeneral', 'chat-bubble-outline'],
  ['BUG', 'categoryBug', 'bug-report'],
  ['BILLING', 'categoryBilling', 'receipt-long'],
  ['COMPLAINT', 'categoryComplaint', 'report'],
] as const;

/** Feedback is offered once, on a resolved ticket that has a staff answer. */
export const canGiveFeedback = (t: SupportTicketDto) =>
  t.status === 'RESOLVED' && !!t.adminResponse?.trim() && !t.customerFeedbackAt;

export function ContactUsScreen() {
  const { t } = useTranslation();
  const [category, setCategory] = useState<string>('GENERAL');
  const [subject, setSubject] = useState('');
  const [message, setMessage] = useState('');
  const [errors, setErrors] = useState<{ subject?: string; message?: string }>({});

  const submit = useMutation({
    mutationFn: () => postSupportTicket({ category, subject: subject.trim(), message: message.trim() }),
    onSuccess: () => {
      void refresh('support');
      toast.success(t('ticketSubmitted'));
      setSubject('');
      setMessage('');
      setCategory('GENERAL');
      router.replace('/support/tickets');
    },
    onError: (e) => toast.error(errorMessage(e, t)),
  });

  const onSubmit = () => {
    const e = { subject: subject.trim() ? undefined : t('subjectRequired'), message: message.trim() ? undefined : t('messageRequired') };
    setErrors(e);
    if (!e.subject && !e.message) submit.mutate();
  };

  return (
    <Screen title={t('contactUs')} scroll padding={16}>
      <View style={{ gap: 16 }}>
        <Text variant="titleMedium" weight={700}>
          {t('howCanWeHelp')}
        </Text>
        <View className="flex-row flex-wrap" style={{ gap: 8 }}>
          {CATEGORIES.map(([code, key, icon]) => (
            <Chip key={code} icon={icon} label={t(key)} selected={category === code} onPress={() => setCategory(code)} />
          ))}
        </View>
        <AppTextField label={t('subject')} value={subject} onChangeText={setSubject} error={errors.subject} />
        <AppTextField label={t('message')} value={message} onChangeText={setMessage} error={errors.message} multiline />
        <AppButton text={t('submit')} loading={submit.isPending} onPress={onSubmit} />
        <AppButton outlined text={t('myTickets')} onPress={() => router.push('/support/tickets')} />
      </View>
    </Screen>
  );
}

export function MyTicketsScreen() {
  const { t } = useTranslation();
  const { colors } = useTheme();
  const tickets = useGetSupportTicket();
  return (
    <Screen title={t('myTickets')}>
      <QueryList
        query={tickets}
        data={tickets.data}
        keyExtractor={(x) => x.id!}
        empty={{ icon: 'confirmation-number', message: t('noTicketsYet'), actionLabel: t('contactUs'), onAction: () => router.push('/support/contact') }}
        renderItem={({ item }) => (
          <Card onPress={() => router.push({ pathname: '/support/tickets/[id]', params: { id: item.id! } })}>
            <View className="flex-row items-center justify-between" style={{ gap: 8 }}>
              <Text weight={700} style={{ flex: 1 }}>
                {item.subject}
              </Text>
              <StatusBadge status={item.status ?? ''} />
            </View>
            <Text style={{ color: colors.textTertiary, fontSize: 12, marginTop: 4 }}>{timeAgo(item.createdAt)}</Text>
          </Card>
        )}
      />
    </Screen>
  );
}

export function TicketDetailScreen() {
  const { id } = useLocalSearchParams<{ id: string }>();
  const { t } = useTranslation();
  const { colors } = useTheme();
  const ticket = useGetSupportTicketId(id);
  const [solved, setSolved] = useState<boolean | null>(null);
  const [rating, setRating] = useState<number | null>(null);
  const [comment, setComment] = useState('');

  const feedback = useMutation({
    mutationFn: () => postSupportTicketIdResolutionFeedback(id, { isSolved: solved!, rating, comment: comment.trim() || null }),
    onSuccess: () => {
      toast.success(t('thanksForFeedback'));
      void refresh('support');
    },
    onError: (e) => toast.error(errorMessage(e, t)),
  });

  if (ticket.isPending) return <Screen title={t('myTickets')}><LoadingView /></Screen>;
  if (ticket.isError) return <Screen title={t('myTickets')}><ErrorView error={ticket.error} onRetry={() => void ticket.refetch()} /></Screen>;
  const tk = ticket.data;
  const canSubmit = solved != null && (!solved || rating != null);

  return (
    <Screen title={tk.subject ?? t('myTickets')}>
      <ScrollView keyboardShouldPersistTaps="handled" contentContainerStyle={{ padding: 16, gap: 12, paddingBottom: 40 }}>
        <SectionHeader label={t('yourRequest')} />
        <Card>
          <Text weight={700}>{tk.subject}</Text>
          <Text style={{ color: colors.textSecondary, marginTop: 6 }}>{tk.message}</Text>
          <Text style={{ color: colors.textTertiary, fontSize: 12, marginTop: 6 }}>{formatDate(tk.createdAt)}</Text>
        </Card>
        <SectionHeader label={t('supportResponse')} />
        <Card>
          <StatusBadge status={tk.status ?? ''} />
          <Text style={{ color: colors.textSecondary, marginTop: 8 }}>{tk.adminResponse ?? t('underReview')}</Text>
          {tk.resolvedAt ? <Text style={{ color: colors.textTertiary, fontSize: 12, marginTop: 6 }}>{formatDate(tk.resolvedAt)}</Text> : null}
        </Card>
        {canGiveFeedback(tk) ? (
          <Card>
            <Text weight={700}>{t('wasThisSolved')}</Text>
            <View style={{ marginTop: 8 }}>
              <Segmented
                options={[
                  ['yes', t('yes')],
                  ['no', t('no')],
                ]}
                value={solved == null ? '' : solved ? 'yes' : 'no'}
                onChange={(v) => setSolved(v === 'yes')}
              />
            </View>
            {solved ? (
              <>
                <Text style={{ marginTop: 12 }}>{t('rateSupportExperience')}</Text>
                <View className="flex-row" style={{ gap: 4, marginTop: 4 }}>
                  {[1, 2, 3, 4, 5].map((n) => (
                    <PressScale key={n} onPress={() => setRating(n)} accessibilityLabel={`${n}`} style={{ padding: 2 }}>
                      <MaterialIcons name={rating != null && n <= rating ? 'star' : 'star-border'} size={32} color={colors.warning} />
                    </PressScale>
                  ))}
                </View>
              </>
            ) : null}
            {solved === false ? <Text style={{ marginTop: 12 }}>{t('whatStillNeedsHelp')}</Text> : null}
            <View style={{ marginTop: 8 }}>
              <AppTextField label={t('commentOptional')} value={comment} onChangeText={setComment} multiline />
            </View>
            <View style={{ marginTop: 12 }}>
              <AppButton text={t('sendFeedback')} disabled={!canSubmit} loading={feedback.isPending} onPress={() => feedback.mutate()} />
            </View>
          </Card>
        ) : null}
      </ScrollView>
    </Screen>
  );
}
