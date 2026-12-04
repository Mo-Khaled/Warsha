/** Port of ai_conversations_screen.dart: past chats, new chat, delete. */
import { View } from 'react-native';
import { router } from 'expo-router';
import { useTranslation } from 'react-i18next';
import { useMutation } from '@tanstack/react-query';
import { MaterialIcons } from '@expo/vector-icons';
import { deleteAiConversationsId, useGetAiConversations } from '@warsha/api';
import { AppButton, Card, PressScale, QueryList, Screen, Text, toast } from '@/components/ui';
import { refresh } from '@/lib/refresh';
import { useTheme } from '@/theme/ThemeProvider';
import { confirm, timeAgo } from './shared';

export function AiConversationsScreen() {
  const { t, i18n } = useTranslation();
  const { colors } = useTheme();
  const conversations = useGetAiConversations();
  const remove = useMutation({
    mutationFn: (id: string) => deleteAiConversationsId(id),
    onSuccess: () => void refresh('ai'),
    onError: () => toast.error(t('deleteConversationFailed')),
  });
  const newChat = () => router.push('/customer/ai/new');

  return (
    <Screen showBack={false} title={t('aiAssistant')}>
      <QueryList
        query={conversations}
        data={conversations.data}
        keyExtractor={(c) => c.id!}
        empty={{ icon: 'smart-toy', message: t('noConversationsYet'), actionLabel: t('startFirstChat'), onAction: newChat }}
        header={
          (conversations.data ?? []).length > 0 ? (
            <View style={{ marginBottom: 12 }}>
              <AppButton icon="add-comment" text={t('askAboutYourCar')} onPress={newChat} />
            </View>
          ) : null
        }
        renderItem={({ item: c }) => (
          <Card onPress={() => router.push({ pathname: '/customer/ai/[id]', params: { id: c.id! } })}>
            <View className="flex-row items-center" style={{ gap: 12 }}>
              <View style={{ flex: 1 }}>
                <Text weight={700}>{(i18n.language === 'ar' && c.vehicleInfoAr) || c.vehicleInfo || t('generalQuestion')}</Text>
                {c.lastMessage ? (
                  <Text numberOfLines={2} style={{ color: colors.textMuted, marginTop: 2 }}>
                    {c.lastMessage}
                  </Text>
                ) : null}
                <Text style={{ color: colors.textTertiary, fontSize: 12, marginTop: 4 }}>{timeAgo(c.createdAt)}</Text>
              </View>
              <PressScale
                accessibilityLabel={t('deleteConversationTitle')}
                style={{ padding: 8 }}
                onPress={() =>
                  confirm({
                    title: t('deleteConversationTitle'),
                    message: t('deleteConversationWarning'),
                    confirmText: t('delete'),
                    cancelText: t('cancel'),
                    destructive: true,
                    onConfirm: () => remove.mutate(c.id!),
                  })
                }
              >
                <MaterialIcons name="delete-outline" size={22} color={colors.textTertiary} />
              </PressScale>
            </View>
          </Card>
        )}
      />
    </Screen>
  );
}
