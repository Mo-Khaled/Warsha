/**
 * Ask a workshop (AI tab): large title with a new-chat button, an inverted
 * card that starts a new question, then past conversations grouped in one
 * card (chat tile, vehicle or "general question", last message, date).
 * Long-press a conversation to delete it. Logic is the port of
 * ai_conversations_screen.dart.
 */
import { View } from 'react-native';
import { router } from 'expo-router';
import { useTranslation } from 'react-i18next';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import { useMutation } from '@tanstack/react-query';
import { deleteAiConversationsId, useGetAiConversations, type AiConversationSummaryDto } from '@warsha/api';
import { Card, Divider, IconTile, LargeTitleHeader, PressScale, QueryList, RoundButton, TAB_BAR_SPACE, Text, toast } from '@/components/ui';
import { ChatCircleText, NotePencil, Sparkle } from '@/components/ui/icons';
import { refresh } from '@/lib/refresh';
import { useTheme } from '@/theme/ThemeProvider';
import { confirm, formatShortDate } from './shared';

export function AiConversationsScreen() {
  const { t } = useTranslation();
  const { colors } = useTheme();
  const insets = useSafeAreaInsets();
  const conversations = useGetAiConversations();
  const remove = useMutation({
    mutationFn: (id: string) => deleteAiConversationsId(id),
    onSuccess: () => void refresh('ai'),
    onError: () => toast.error(t('deleteConversationFailed')),
  });
  const newChat = () => router.push('/customer/ai/new');
  const askDelete = (id: string) =>
    confirm({
      title: t('deleteConversationTitle'),
      message: t('deleteConversationWarning'),
      confirmText: t('delete'),
      cancelText: t('cancel'),
      destructive: true,
      onConfirm: () => remove.mutate(id),
    });
  const list = conversations.data ?? [];

  return (
    <View style={{ flex: 1, backgroundColor: colors.background, paddingTop: insets.top }}>
      <LargeTitleHeader title={t('tabAsk')} actions={<RoundButton icon={NotePencil} onPress={newChat} accessibilityLabel={t('askAboutYourCar')} />} />
      <QueryList
        query={conversations}
        // One item: the whole history card (rows share a card).
        data={list.length ? [list] : []}
        keyExtractor={() => 'history'}
        contentPadding={20}
        bottomInset={TAB_BAR_SPACE + insets.bottom}
        header={<AskCard onPress={newChat} />}
        empty={{ icon: Sparkle, message: t('noConversationsYet'), actionLabel: t('startFirstChat'), onAction: newChat }}
        renderItem={({ item }) => (
          <View style={{ gap: 8, marginTop: 24 }}>
            <Text variant="subhead" weight={600} style={{ color: colors.textSecondary, paddingHorizontal: 4 }}>
              {t('pastConversations')}
            </Text>
            <Card padding={0} style={{ paddingHorizontal: 16 }}>
              {item.map((c, i) => (
                <View key={c.id}>
                  {i > 0 ? <Divider /> : null}
                  <ConversationRow conversation={c} onDelete={() => askDelete(c.id!)} />
                </View>
              ))}
            </Card>
          </View>
        )}
      />
    </View>
  );
}

/** Inverted card with a fake field: tapping anywhere starts a new chat. */
function AskCard({ onPress }: { onPress: () => void }) {
  const { t } = useTranslation();
  const { colors } = useTheme();
  return (
    <Card inverted onPress={onPress} padding={20} accessibilityLabel={t('askAboutYourCar')}>
      <Text variant="title" weight={700} style={{ color: colors.onPrimary }}>
        {t('aiHeroTitle')}
      </Text>
      <Text style={{ color: colors.onPrimary, opacity: 0.75, fontSize: 15, lineHeight: 21, marginTop: 4 }}>{t('aiHeroBody')}</Text>
      <View style={{ marginTop: 16, height: 48, borderRadius: 24, backgroundColor: colors.background, justifyContent: 'center', paddingHorizontal: 18 }}>
        <Text style={{ color: colors.textTertiary, fontSize: 16 }}>{t('typeYourQuestion')}</Text>
      </View>
    </Card>
  );
}

function ConversationRow({ conversation: c, onDelete }: { conversation: AiConversationSummaryDto; onDelete: () => void }) {
  const { t, i18n } = useTranslation();
  const { colors } = useTheme();
  const title = (i18n.language === 'ar' && c.vehicleInfoAr) || c.vehicleInfo || t('generalQuestion');
  return (
    <PressScale
      haptic={false}
      profile="card"
      onPress={() => router.push({ pathname: '/customer/ai/[id]', params: { id: c.id! } })}
      onLongPress={onDelete}
      accessibilityLabel={title}
      accessibilityHint={c.lastMessage ?? undefined}
      accessibilityActions={[{ name: 'delete', label: t('deleteConversationTitle') }]}
      onAccessibilityAction={(e) => e.nativeEvent.actionName === 'delete' && onDelete()}
    >
      <View className="flex-row items-center" style={{ gap: 14, paddingVertical: 14 }}>
        <IconTile icon={ChatCircleText} />
        <View style={{ flex: 1 }}>
          <Text weight={600} style={{ fontSize: 16, lineHeight: 22 }} numberOfLines={1}>
            {title}
          </Text>
          {c.lastMessage ? (
            <Text style={{ color: colors.textSecondary, fontSize: 14, lineHeight: 19, marginTop: 1 }} numberOfLines={1}>
              {c.lastMessage}
            </Text>
          ) : null}
        </View>
        <Text style={{ color: colors.textTertiary, fontSize: 13, alignSelf: 'flex-start', paddingTop: 2 }}>{formatShortDate(c.createdAt)}</Text>
      </View>
    </PressScale>
  );
}
