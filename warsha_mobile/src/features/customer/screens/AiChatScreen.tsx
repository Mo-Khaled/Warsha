/**
 * AI chat: a centred title with the conversation's car in a pill, user
 * messages as inverted bubbles, assistant answers as cards (labelled, with
 * sources and a first-diagnosis note), and a composer with the daily quota.
 * Port of ai_chat_screen.dart and ai_chat_cubit.dart.
 * /customer/ai/new: pick a vehicle (auto when there's one) or ask a general
 * question; nothing is sent until the first message (a local draft).
 * /customer/ai/[id]: an existing conversation.
 */
import { useEffect, useRef, useState, type ReactNode } from 'react';
import { FlatList, Linking, TextInput, View } from 'react-native';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import { router, useLocalSearchParams } from 'expo-router';
import { useTranslation } from 'react-i18next';
import { useMutation, useQueryClient } from '@tanstack/react-query';
import {
  deleteAiConversationsId,
  getGetAiConversationsIdQueryKey,
  postAiAsk,
  useGetAiConversationsId,
  useGetSubscriptionFeatures,
  useGetVehicle,
  type AiMessageDto,
  type VehicleDto,
} from '@warsha/api';
import { Card, EmptyState, ErrorView, FilterPill, Icon, ListGroup, ListRow, LoadingView, PressScale, RoundButton, Screen, Text, toast } from '@/components/ui';
import { Car, PaperPlaneRight, Question, Sparkle, Trash, WarningCircle } from '@/components/ui/icons';
import { fontFamily } from '@/theme/fonts';
import { errorMessage } from '@/lib/errors';
import { localizeDigits } from '@/lib/locale';
import { refresh } from '@/lib/refresh';
import { useTheme } from '@/theme/ThemeProvider';
import { withAlpha } from '@/theme/color';
import { aiDailyLimit } from '../logic/bookings';
import { vehicleTitleWithYear } from '../logic/vehicles';
import { confirm } from './shared';
import { UNLIMITED } from '@/features/subscription/logic';

/** Backend sentinel for an unlimited daily quota (int.MaxValue). */

type Draft = { vehicleId: string | null; label: string };

export function AiChatScreen() {
  const { id } = useLocalSearchParams<{ id?: string }>();
  const [conversationId, setConversationId] = useState<string | null>(id ?? null);
  const [draft, setDraft] = useState<Draft | null>(null);
  const { t } = useTranslation();

  if (conversationId) return <Conversation id={conversationId} />;
  if (!draft) return <VehiclePicker onPicked={setDraft} />;
  return (
    <ChatView
      vehicleLabel={draft.vehicleId ? draft.label : undefined}
      messages={[]}
      vehicleId={draft.vehicleId}
      onFirstAnswer={setConversationId}
      emptyHint={draft.vehicleId ? t('askFirstQuestionAbout', { vehicle: draft.label }) : t('askFirstQuestionGeneral')}
    />
  );
}

function VehiclePicker({ onPicked }: { onPicked: (d: Draft) => void }) {
  const { t } = useTranslation();
  const vehicles = useGetVehicle();
  const list = vehicles.data ?? [];
  const pick = (v: VehicleDto | null) => onPicked(v ? { vehicleId: v.id!, label: vehicleTitleWithYear(v) } : { vehicleId: null, label: t('generalQuestion') });

  useEffect(() => {
    if (list.length === 1) pick(list[0]!);
    // Auto-select once when the single vehicle arrives.
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [list.length]);

  if (vehicles.isPending || list.length === 1) return <Screen title={t('tabAsk')}><LoadingView /></Screen>;
  if (vehicles.isError) return <Screen title={t('tabAsk')}><ErrorView error={vehicles.error} onRetry={() => void vehicles.refetch()} /></Screen>;
  if (list.length === 0) {
    return (
      <Screen title={t('tabAsk')}>
        <EmptyState icon={Car} message={t('addVehicleFirstForAi')} actionLabel={t('addVehicle')} onAction={() => router.push('/customer/vehicles/add')} />
      </Screen>
    );
  }
  return (
    <Screen title={t('tabAsk')} scroll padding={20}>
      <Text variant="title" weight={700} style={{ marginBottom: 12 }}>
        {t('whichCarToAskAbout')}
      </Text>
      <ListGroup>
        {list.map((v) => (
          <ListRow key={v.id} icon={Car} title={vehicleTitleWithYear(v)} onPress={() => pick(v)} />
        ))}
        <ListRow icon={Question} title={t('askGeneralQuestion')} onPress={() => pick(null)} />
      </ListGroup>
    </Screen>
  );
}

function Conversation({ id }: { id: string }) {
  const { t, i18n } = useTranslation();
  const conversation = useGetAiConversationsId(id);
  const remove = useMutation({
    mutationFn: () => deleteAiConversationsId(id),
    onSuccess: () => {
      void refresh('ai');
      router.back();
    },
    onError: () => toast.error(t('deleteConversationFailed')),
  });

  if (conversation.isPending) return <Screen title={t('tabAsk')}><LoadingView /></Screen>;
  if (conversation.isError) return <Screen title={t('tabAsk')}><ErrorView error={conversation.error} onRetry={() => void conversation.refetch()} /></Screen>;
  const c = conversation.data;
  const title = (i18n.language === 'ar' && c.vehicleInfoAr) || c.vehicleInfo || t('generalQuestion');
  return (
    <ChatView
      vehicleLabel={c.vehicleId ? title : undefined}
      conversationId={id}
      messages={c.messages ?? []}
      onDelete={() =>
        confirm({
          title: t('deleteConversationTitle'),
          message: t('deleteConversationWarning'),
          confirmText: t('delete'),
          cancelText: t('cancel'),
          destructive: true,
          onConfirm: () => remove.mutate(),
        })
      }
    />
  );
}

function ChatView({
  vehicleLabel,
  messages,
  conversationId,
  vehicleId,
  onFirstAnswer,
  onDelete,
  emptyHint,
}: {
  /** The conversation's car, shown in a pill; none for a general question. */
  vehicleLabel?: string;
  messages: AiMessageDto[];
  conversationId?: string;
  vehicleId?: string | null;
  onFirstAnswer?: (conversationId: string) => void;
  onDelete?: () => void;
  emptyHint?: string;
}) {
  const { t, i18n } = useTranslation();
  const { colors } = useTheme();
  const insets = useSafeAreaInsets();
  const qc = useQueryClient();
  const features = useGetSubscriptionFeatures();
  const [text, setText] = useState('');
  const [pending, setPending] = useState<string | null>(null);
  const [limitError, setLimitError] = useState<number | null>(null);
  const listRef = useRef<FlatList<AiMessageDto>>(null);

  const ask = useMutation({
    mutationFn: (question: string) =>
      postAiAsk({ question, conversationId: conversationId ?? null, vehicleId: conversationId ? null : (vehicleId ?? null), uiLanguage: i18n.language }),
    onSuccess: async (res) => {
      await qc.invalidateQueries({ queryKey: getGetAiConversationsIdQueryKey(res.conversationId!) });
      void refresh('ai');
      if (!conversationId) onFirstAnswer?.(res.conversationId!);
    },
    onError: (e, question) => {
      // Give the question back so it can be sent again without retyping.
      setText((current) => current || question);
      const limit = aiDailyLimit(e);
      if (limit != null) setLimitError(limit);
      else toast.error(errorMessage(e, t));
    },
    onSettled: () => setPending(null),
  });

  const send = (q = text.trim()) => {
    if (!q || ask.isPending) return;
    setPending(q);
    setText('');
    ask.mutate(q);
  };

  const remaining = features.data?.remainingAiMessages;
  const shown: AiMessageDto[] = pending ? [...messages, { id: 'pending', role: 'user', message: pending }] : messages;
  const canSend = !!text.trim() && !ask.isPending;

  return (
    <Screen
      title={t('tabAsk')}
      actions={
        <>
          {vehicleLabel ? <VehiclePill label={vehicleLabel} /> : null}
          {onDelete ? <RoundButton icon={Trash} onPress={onDelete} accessibilityLabel={t('deleteConversationTitle')} /> : null}
        </>
      }
    >
      <FlatList
        ref={listRef}
        data={shown}
        keyExtractor={(m, i) => m.id ?? String(i)}
        contentContainerStyle={{ padding: 20, gap: 12, flexGrow: 1 }}
        keyboardShouldPersistTaps="handled"
        onContentSizeChange={() => listRef.current?.scrollToEnd({ animated: true })}
        ListEmptyComponent={
          <View style={{ flex: 1, justifyContent: 'center', alignItems: 'center', gap: 16 }}>
            <View style={{ width: 56, height: 56, borderRadius: 18, backgroundColor: withAlpha(colors.accent, 0.15), alignItems: 'center', justifyContent: 'center' }}>
              <Icon icon={Sparkle} size={28} color={colors.accent} weight="fill" />
            </View>
            <Text variant="headline" style={{ textAlign: 'center', color: colors.textSecondary, paddingHorizontal: 12 }}>
              {emptyHint}
            </Text>
            <View className="flex-row flex-wrap justify-center" style={{ gap: 8 }}>
              <FilterPill label={t('suggestedQuestionNextService')} onPress={() => send(t('suggestedQuestionNextService'))} />
              <FilterPill label={t('suggestedQuestionCheckEngine')} onPress={() => send(t('suggestedQuestionCheckEngine'))} />
            </View>
          </View>
        }
        renderItem={({ item }) => <Bubble message={item} />}
        ListFooterComponent={
          ask.isPending ? (
            <AssistantCard>
              <Text style={{ color: colors.textSecondary }}>{t('thinking')}</Text>
            </AssistantCard>
          ) : limitError != null ? (
            <View className="flex-row" style={{ gap: 10, padding: 14, borderRadius: 16, backgroundColor: withAlpha(colors.error, 0.12) }}>
              <Icon icon={WarningCircle} size={20} color={colors.error} weight="fill" />
              <Text weight={500} style={{ color: colors.error, flex: 1 }}>
                {t('aiDailyLimitReached', { count: limitError })}
              </Text>
            </View>
          ) : undefined
        }
      />
      <View style={{ borderTopWidth: 1, borderColor: colors.divider, paddingHorizontal: 16, paddingTop: 10, paddingBottom: insets.bottom + 10, gap: 10 }}>
        {remaining != null ? (
          <View className="flex-row items-center justify-between" style={{ gap: 12 }}>
            <Text style={{ color: colors.textSecondary, fontSize: 13 }}>
              {remaining === UNLIMITED ? t('unlimited') : localizeDigits(t('aiMessagesLeft', { count: remaining }))}
            </Text>
            {remaining !== UNLIMITED ? (
              <PressScale haptic={false} accessibilityRole="link" onPress={() => router.push('/subscription/plans')}>
                <Text weight={600} style={{ fontSize: 13, textDecorationLine: 'underline' }}>
                  {t('aiUnlimitedWithPro')}
                </Text>
              </PressScale>
            ) : null}
          </View>
        ) : null}
        <View className="flex-row items-end" style={{ gap: 10 }}>
          <TextInput
            value={text}
            onChangeText={setText}
            multiline
            placeholder={t('describeCarProblem')}
            placeholderTextColor={colors.textTertiary}
            selectionColor={colors.textPrimary}
            cursorColor={colors.textPrimary}
            accessibilityLabel={t('typeYourQuestion')}
            style={{
              flex: 1,
              minHeight: 48,
              maxHeight: 140,
              borderRadius: 24,
              borderWidth: 1,
              borderColor: colors.border,
              backgroundColor: colors.card,
              paddingHorizontal: 18,
              paddingTop: 13,
              paddingBottom: 13,
              fontSize: 16,
              fontFamily: fontFamily(400),
              color: colors.textPrimary,
              textAlign: i18n.language === 'ar' ? 'right' : 'left',
            }}
          />
          <PressScale
            onPress={() => send()}
            disabled={!canSend}
            accessibilityRole="button"
            accessibilityLabel={t('send')}
            style={{ width: 48, height: 48, borderRadius: 24, backgroundColor: colors.primary, opacity: canSend ? 1 : 0.35, alignItems: 'center', justifyContent: 'center' }}
          >
            <Icon icon={PaperPlaneRight} size={22} color={colors.onPrimary} weight="fill" directional />
          </PressScale>
        </View>
      </View>
    </Screen>
  );
}

function VehiclePill({ label }: { label: string }) {
  const { colors } = useTheme();
  return (
    <View
      className="flex-row items-center"
      style={{ gap: 6, height: 36, paddingHorizontal: 12, borderRadius: 18, backgroundColor: colors.cardHighlight, maxWidth: 140 }}
      accessible
      accessibilityLabel={label}
    >
      <Icon icon={Car} size={16} color={colors.textPrimary} weight="fill" />
      <Text weight={600} style={{ fontSize: 14, flexShrink: 1 }} numberOfLines={1}>
        {label}
      </Text>
    </View>
  );
}

/** Assistant answer: a card with a small "Assistant" label above the content. */
function AssistantCard({ children }: { children: ReactNode }) {
  const { t } = useTranslation();
  const { colors } = useTheme();
  return (
    <Card style={{ marginEnd: 24 }}>
      <View className="flex-row items-center" style={{ gap: 6, marginBottom: 6 }}>
        <Icon icon={Sparkle} size={14} color={colors.accent} weight="fill" />
        <Text style={{ color: colors.textSecondary, fontSize: 13 }}>{t('aiAssistantLabel')}</Text>
      </View>
      {children}
    </Card>
  );
}

function Bubble({ message: m }: { message: AiMessageDto }) {
  const { t } = useTranslation();
  const { colors } = useTheme();
  const isUser = (m.role ?? '').toLowerCase() === 'user';
  if (isUser) {
    return (
      <View style={{ alignSelf: 'flex-end', maxWidth: '82%', paddingHorizontal: 16, paddingVertical: 12, borderRadius: 22, borderBottomEndRadius: 6, backgroundColor: colors.primary }}>
        <Text selectable style={{ color: colors.onPrimary, fontSize: 16, lineHeight: 23 }}>
          {m.message}
        </Text>
      </View>
    );
  }
  const sources = (m.sources ?? []).filter((s) => s.url);
  return (
    <AssistantCard>
      <Text selectable style={{ fontSize: 16, lineHeight: 24 }}>
        {m.message}
      </Text>
      {sources.length > 0 ? (
        <View style={{ marginTop: 10, gap: 4 }}>
          <Text weight={600} style={{ fontSize: 13, color: colors.textSecondary }}>
            {t('sources')}
          </Text>
          {sources.map((s, i) => (
            <Text
              key={i}
              style={{ color: colors.accent, fontSize: 13 }}
              accessibilityRole="link"
              accessibilityLabel={t('openSource', { title: s.title ?? s.url })}
              onPress={() => void Linking.openURL(s.url!).catch(() => undefined)}
            >
              {s.title ?? s.url}
            </Text>
          ))}
        </View>
      ) : null}
      <Text style={{ color: colors.textTertiary, fontSize: 12, marginTop: 10 }}>{t('aiDisclaimer')}</Text>
    </AssistantCard>
  );
}
