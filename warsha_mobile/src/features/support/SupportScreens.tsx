/**
 * Support: a form card (category pills, subject, message, send) with your
 * recent requests under it; my tickets as one grouped card with status
 * chips; ticket detail as request / response cards and the feedback card.
 * Ports of contact_us_screen.dart, my_tickets_screen.dart and
 * ticket_detail_screen.dart. Shared by every signed-in role.
 */
import { useState } from 'react';
import { ScrollView, View } from 'react-native';
import { router, useLocalSearchParams } from 'expo-router';
import { useTranslation } from 'react-i18next';
import { useMutation } from '@tanstack/react-query';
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
  Divider,
  ErrorView,
  FilterPill,
  IconTile,
  LoadingView,
  PressScale,
  QueryList,
  RatingInput,
  Screen,
  SectionHeader,
  Segmented,
  StatusChip,
  Text,
  toast,
} from '@/components/ui';
import { Bug, ChatCircle, Lifebuoy, Megaphone, Receipt } from '@/components/ui/icons';
import { errorMessage } from '@/lib/errors';
import { refresh } from '@/lib/refresh';
import { useTheme } from '@/theme/ThemeProvider';
import { formatDate, formatShortDate } from '@/features/customer/screens/shared';

const CATEGORIES = [
  ['GENERAL', 'categoryGeneral', ChatCircle],
  ['BUG', 'categoryBug', Bug],
  ['BILLING', 'categoryBilling', Receipt],
  ['COMPLAINT', 'categoryComplaint', Megaphone],
] as const;

/** Feedback is offered once, on a resolved ticket that has a staff answer. */
export const canGiveFeedback = (t: SupportTicketDto) =>
  t.status === 'RESOLVED' && !!t.adminResponse?.trim() && !t.customerFeedbackAt;

export function ContactUsScreen() {
  const { t } = useTranslation();
  const { colors } = useTheme();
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
    <Screen title={t('contactUs')} scroll padding={20}>
      <View style={{ gap: 8 }}>
        <Card padding={20}>
          <Text variant="title" weight={700}>
            {t('howCanWeHelp')}
          </Text>
          <Text style={{ color: colors.textSecondary, fontSize: 15, marginTop: 2 }}>{t('supportSubtitle')}</Text>
          <View className="flex-row flex-wrap" style={{ gap: 8, marginTop: 16 }}>
            {CATEGORIES.map(([code, key, icon]) => (
              <FilterPill key={code} icon={icon} label={t(key)} selected={category === code} onPress={() => setCategory(code)} />
            ))}
          </View>
          <View style={{ gap: 12, marginTop: 16 }}>
            <AppTextField label={t('subject')} value={subject} onChangeText={setSubject} error={errors.subject} />
            <AppTextField label={t('message')} value={message} onChangeText={setMessage} error={errors.message} multiline />
            <AppButton text={t('submit')} loading={submit.isPending} onPress={onSubmit} />
          </View>
        </Card>
        <RecentTickets />
      </View>
    </Screen>
  );
}

/** Up to three latest tickets under the form, with a link to all of them. */
function RecentTickets() {
  const { t } = useTranslation();
  const tickets = useGetSupportTicket();
  const list = (tickets.data ?? []).slice(0, 3);
  if (!list.length) return null;
  return (
    <>
      <SectionHeader label={t('recentTickets')} action={(tickets.data ?? []).length > list.length ? { label: t('seeAll'), onPress: () => router.push('/support/tickets') } : undefined} />
      <TicketGroup tickets={list} />
    </>
  );
}

function TicketGroup({ tickets }: { tickets: SupportTicketDto[] }) {
  return (
    <Card padding={0} style={{ paddingHorizontal: 16 }}>
      {tickets.map((x, i) => (
        <View key={x.id}>
          {i > 0 ? <Divider /> : null}
          <TicketRow ticket={x} />
        </View>
      ))}
    </Card>
  );
}

function TicketRow({ ticket: x }: { ticket: SupportTicketDto }) {
  const { colors } = useTheme();
  return (
    <PressScale haptic={false} profile="card" onPress={() => router.push({ pathname: '/support/tickets/[id]', params: { id: x.id! } })} accessibilityLabel={x.subject ?? undefined}>
      <View className="flex-row items-center" style={{ gap: 14, paddingVertical: 14 }}>
        <IconTile icon={Lifebuoy} />
        <View style={{ flex: 1 }}>
          <Text weight={600} style={{ fontSize: 16 }} numberOfLines={1}>
            {x.subject}
          </Text>
          <Text style={{ color: colors.textSecondary, fontSize: 13, marginTop: 1 }}>{formatShortDate(x.createdAt)}</Text>
        </View>
        {x.status ? <StatusChip status={x.status} size="small" /> : null}
      </View>
    </PressScale>
  );
}

export function MyTicketsScreen() {
  const { t } = useTranslation();
  const tickets = useGetSupportTicket();
  const list = tickets.data ?? [];
  return (
    <Screen title={t('myTickets')}>
      <QueryList
        query={tickets}
        data={list.length ? [list] : []}
        keyExtractor={() => 'tickets'}
        empty={{ icon: Lifebuoy, message: t('noTicketsYet'), actionLabel: t('contactUs'), onAction: () => router.push('/support/contact') }}
        renderItem={({ item }) => <TicketGroup tickets={item} />}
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
      <ScrollView keyboardShouldPersistTaps="handled" contentContainerStyle={{ padding: 20, gap: 8, paddingBottom: 40 }}>
        <SectionHeader label={t('yourRequest')} />
        <Card>
          <View className="flex-row items-center" style={{ gap: 10 }}>
            <Text variant="headline" weight={700} style={{ flex: 1 }}>
              {tk.subject}
            </Text>
            {tk.status ? <StatusChip status={tk.status} size="small" /> : null}
          </View>
          <Text style={{ fontSize: 16, lineHeight: 23, marginTop: 8 }}>{tk.message}</Text>
          <Text style={{ color: colors.textTertiary, fontSize: 13, marginTop: 8 }}>{formatDate(tk.createdAt)}</Text>
        </Card>
        <SectionHeader label={t('supportResponse')} />
        <Card>
          <Text style={{ fontSize: 16, lineHeight: 23, color: tk.adminResponse ? colors.textPrimary : colors.textSecondary }}>{tk.adminResponse ?? t('underReview')}</Text>
          {tk.resolvedAt ? <Text style={{ color: colors.textTertiary, fontSize: 13, marginTop: 8 }}>{formatDate(tk.resolvedAt)}</Text> : null}
        </Card>
        {canGiveFeedback(tk) ? (
          <Card style={{ marginTop: 16 }}>
            <Text variant="headline" weight={700}>
              {t('wasThisSolved')}
            </Text>
            <View style={{ marginTop: 10 }}>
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
                <Text style={{ marginTop: 14, color: colors.textSecondary }}>{t('rateSupportExperience')}</Text>
                <View style={{ marginTop: 6 }}>
                  <RatingInput value={rating ?? 0} onChange={setRating} size={34} />
                </View>
              </>
            ) : null}
            {solved === false ? <Text style={{ marginTop: 14, color: colors.textSecondary }}>{t('whatStillNeedsHelp')}</Text> : null}
            <View style={{ marginTop: 12 }}>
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
