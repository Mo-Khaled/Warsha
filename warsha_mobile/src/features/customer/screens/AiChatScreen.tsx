/**
 * Port of ai_chat_screen.dart and ai_chat_cubit.dart.
 * /customer/ai/new: pick a vehicle (auto when there's one) or ask a general
 * question; nothing is sent until the first message (a local draft).
 * /customer/ai/[id]: an existing conversation.
 */
import { useEffect, useRef, useState } from 'react';
import { FlatList, Linking, View } from 'react-native';
import { router, useLocalSearchParams } from 'expo-router';
import { useTranslation } from 'react-i18next';
import { useMutation, useQueryClient } from '@tanstack/react-query';
import { MaterialIcons } from '@expo/vector-icons';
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
import { AppButton, AppTextField, Card, Chip, EmptyState, ErrorView, ListRow, LoadingView, PressScale, Screen, Text, toast } from '@/components/ui';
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
      title={draft.label}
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

  if (vehicles.isPending || list.length === 1) return <Screen title={t('aiChat')}><LoadingView /></Screen>;
  if (vehicles.isError) return <Screen title={t('aiChat')}><ErrorView error={vehicles.error} onRetry={() => void vehicles.refetch()} /></Screen>;
  if (list.length === 0) {
    return (
      <Screen title={t('aiChat')}>
        <EmptyState icon="directions-car" message={t('addVehicleFirstForAi')} actionLabel={t('addVehicle')} onAction={() => router.push('/customer/vehicles/add')} />
      </Screen>
    );
  }
  return (
    <Screen title={t('aiChat')} scroll padding={16}>
      <Text variant="titleMedium" weight={700} style={{ marginBottom: 8 }}>
        {t('whichCarToAskAbout')}
      </Text>
      <Card>
        {list.map((v) => (
          <ListRow key={v.id} icon="directions-car" title={vehicleTitleWithYear(v)} onPress={() => pick(v)} />
        ))}
        <ListRow icon="help-outline" title={t('askGeneralQuestion')} onPress={() => pick(null)} />
      </Card>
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

  if (conversation.isPending) return <Screen title={t('aiChat')}><LoadingView /></Screen>;
  if (conversation.isError) return <Screen title={t('aiChat')}><ErrorView error={conversation.error} onRetry={() => void conversation.refetch()} /></Screen>;
  const c = conversation.data;
  const title = (i18n.language === 'ar' && c.vehicleInfoAr) || c.vehicleInfo || t('generalQuestion');
  return (
    <ChatView
      title={title}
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
  title,
  messages,
  conversationId,
  vehicleId,
  onFirstAnswer,
  onDelete,
  emptyHint,
}: {
  title: string;
  messages: AiMessageDto[];
  conversationId?: string;
  vehicleId?: string | null;
  onFirstAnswer?: (conversationId: string) => void;
  onDelete?: () => void;
  emptyHint?: string;
}) {
  const { t, i18n } = useTranslation();
  const { colors } = useTheme();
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
    onError: (e) => {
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

  return (
    <Screen
      title={title}
      actions={
        onDelete ? (
          <PressScale onPress={onDelete} accessibilityLabel={t('deleteConversationTitle')} style={{ padding: 10 }}>
            <MaterialIcons name="delete-outline" size={22} color={colors.textPrimary} />
          </PressScale>
        ) : undefined
      }
    >
      {remaining != null ? (
        <Text style={{ color: colors.textMuted, fontSize: 12, paddingHorizontal: 16, textAlign: 'right' }}>
          {remaining === UNLIMITED ? t('unlimited') : localizeDigits(t('aiMessagesLeft', { count: remaining }))}
        </Text>
      ) : null}
      <FlatList
        ref={listRef}
        data={shown}
        keyExtractor={(m, i) => m.id ?? String(i)}
        contentContainerStyle={{ padding: 16, gap: 10, flexGrow: 1 }}
        onContentSizeChange={() => listRef.current?.scrollToEnd({ animated: true })}
        ListEmptyComponent={
          <View style={{ flex: 1, justifyContent: 'center', gap: 12 }}>
            <Text style={{ color: colors.textMuted, textAlign: 'center' }}>{emptyHint}</Text>
            <View className="flex-row flex-wrap justify-center" style={{ gap: 8 }}>
              <Chip label={t('suggestedQuestionNextService')} onPress={() => send(t('suggestedQuestionNextService'))} />
              <Chip label={t('suggestedQuestionCheckEngine')} onPress={() => send(t('suggestedQuestionCheckEngine'))} />
            </View>
          </View>
        }
        renderItem={({ item }) => <Bubble message={item} />}
        ListFooterComponent={
          ask.isPending ? (
            <Text style={{ color: colors.textMuted, marginTop: 10 }}>{t('thinking')}</Text>
          ) : limitError != null ? (
            <Card style={{ marginTop: 10, borderColor: colors.error }}>
              <Text style={{ color: colors.error }}>{t('aiDailyLimitReached', { count: limitError })}</Text>
            </Card>
          ) : undefined
        }
      />
      <View className="flex-row items-end" style={{ gap: 8, padding: 12, borderTopWidth: 1, borderColor: colors.border }}>
        <View style={{ flex: 1 }}>
          <AppTextField label={t('typeYourQuestion')} value={text} onChangeText={setText} multiline />
        </View>
        <View style={{ width: 56 }}>
          <AppButton icon="send" text="" onPress={() => send()} disabled={!text.trim() || ask.isPending} />
        </View>
      </View>
    </Screen>
  );
}

function Bubble({ message: m }: { message: AiMessageDto }) {
  const { t } = useTranslation();
  const { colors } = useTheme();
  const isUser = (m.role ?? '').toLowerCase() === 'user';
  return (
    <View
      style={{
        alignSelf: isUser ? 'flex-end' : 'flex-start',
        maxWidth: '85%',
        padding: 12,
        borderRadius: 14,
        backgroundColor: isUser ? withAlpha(colors.primary, 0.18) : colors.card,
        borderWidth: isUser ? 0 : 1,
        borderColor: colors.border,
      }}
    >
      <Text selectable>{m.message}</Text>
      {!isUser && (m.sources ?? []).length > 0 ? (
        <View style={{ marginTop: 8, gap: 4 }}>
          <Text weight={700} style={{ fontSize: 12, color: colors.textMuted }}>
            {t('sources')}
          </Text>
          {m.sources!.map((s, i) =>
            s.url ? (
              <Text
                key={i}
                style={{ color: colors.primary, fontSize: 12 }}
                accessibilityRole="link"
                accessibilityLabel={t('openSource', { title: s.title ?? s.url })}
                onPress={() => void Linking.openURL(s.url!).catch(() => undefined)}
              >
                {s.title ?? s.url}
              </Text>
            ) : null,
          )}
        </View>
      ) : null}
    </View>
  );
}
