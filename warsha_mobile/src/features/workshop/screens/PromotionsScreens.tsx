/**
 * Port of owner_promotions_screen.dart: the owner's promotions with
 * create / edit / delete. The bottom-sheet form became its own screen, and
 * delete now asks first.
 */
import { useState } from 'react';
import { Switch, View } from 'react-native';
import { router, useLocalSearchParams } from 'expo-router';
import { useTranslation } from 'react-i18next';
import { useMutation } from '@tanstack/react-query';
import { MaterialIcons } from '@expo/vector-icons';
import { deleteAnnouncementMineId, postAnnouncementMine, putAnnouncementMineId, useGetAnnouncementMine, type AnnouncementDto } from '@warsha/api';
import { AppButton, AppTextField, Card, DateTimeField, ErrorView, LoadingView, PressScale, QueryList, Screen, Text, toast } from '@/components/ui';
import { errorMessage } from '@/lib/errors';
import { refresh } from '@/lib/refresh';
import { useTheme } from '@/theme/ThemeProvider';
import { confirm, formatDate } from '@/features/customer/screens/shared';
import { toApiDate } from '@/features/customer/logic/bookings';

export function PromotionsScreen() {
  const { t } = useTranslation();
  const { colors } = useTheme();
  const promotions = useGetAnnouncementMine();
  const remove = useMutation({
    mutationFn: (id: string) => deleteAnnouncementMineId(id),
    onSuccess: () => void refresh('promotions'),
    onError: (e) => toast.error(errorMessage(e, t)),
  });

  return (
    <Screen
      title={t('promotionsTitle')}
      actions={
        <PressScale onPress={() => router.push('/workshop/promotions/edit')} accessibilityLabel={t('newPromotion')} style={{ padding: 10 }}>
          <MaterialIcons name="add" size={24} color={colors.textPrimary} />
        </PressScale>
      }
    >
      <QueryList
        query={promotions}
        data={promotions.data}
        keyExtractor={(p) => p.id!}
        empty={{ icon: 'campaign', message: t('noPromotions'), actionLabel: t('newPromotion'), onAction: () => router.push('/workshop/promotions/edit') }}
        renderItem={({ item: p }) => (
          <Card>
            <View className="flex-row items-center" style={{ gap: 8 }}>
              <Text weight={700} style={{ flex: 1 }}>
                {p.title}
              </Text>
              <Text style={{ color: p.isActive ? colors.success : colors.textMuted, fontSize: 12 }}>{p.isActive ? t('active') : t('hiddenLabel')}</Text>
            </View>
            <Text style={{ color: colors.textSecondary, marginTop: 6 }}>{p.body}</Text>
            {p.validUntil ? <Text style={{ color: colors.textTertiary, fontSize: 12, marginTop: 6 }}>{t('validUntilDate', { date: formatDate(p.validUntil) })}</Text> : null}
            <View className="flex-row justify-end" style={{ gap: 16, marginTop: 8 }}>
              <PressScale onPress={() => router.push({ pathname: '/workshop/promotions/edit', params: { id: p.id! } })} accessibilityRole="button" style={{ padding: 6 }}>
                <Text weight={700} style={{ color: colors.primary }}>
                  {t('editLabel')}
                </Text>
              </PressScale>
              <PressScale
                onPress={() =>
                  confirm({
                    title: t('delete'),
                    message: t('deletePromotionConfirm', { title: p.title }),
                    confirmText: t('delete'),
                    cancelText: t('cancel'),
                    destructive: true,
                    onConfirm: () => remove.mutate(p.id!),
                  })
                }
                accessibilityRole="button"
                style={{ padding: 6 }}
              >
                <Text weight={700} style={{ color: colors.error }}>
                  {t('delete')}
                </Text>
              </PressScale>
            </View>
          </Card>
        )}
      />
    </Screen>
  );
}

/** New (no id) or edit (id) promotion. */
export function PromotionFormScreen() {
  const { id } = useLocalSearchParams<{ id?: string }>();
  const { t } = useTranslation();
  const promotions = useGetAnnouncementMine({ query: { enabled: !!id } });
  const title = id ? t('editPromotion') : t('newPromotion');
  if (id && promotions.isPending) return <Screen title={title}><LoadingView /></Screen>;
  if (id && promotions.isError) return <Screen title={title}><ErrorView error={promotions.error} onRetry={() => void promotions.refetch()} /></Screen>;
  const existing = id ? promotions.data?.find((p) => p.id === id) : undefined;
  if (id && !existing) return <Screen title={title}><ErrorView message={t('unexpectedError')} /></Screen>;
  return <PromotionForm key={id ?? 'new'} existing={existing} />;
}

function PromotionForm({ existing }: { existing?: AnnouncementDto }) {
  const { t } = useTranslation();
  const { colors } = useTheme();
  const [title, setTitle] = useState(existing?.title ?? '');
  const [body, setBody] = useState(existing?.body ?? '');
  const [validUntil, setValidUntil] = useState<Date | null>(existing?.validUntil ? new Date(existing.validUntil) : null);
  const [isActive, setIsActive] = useState(existing?.isActive ?? true);
  const [submitted, setSubmitted] = useState(false);
  const today = new Date();
  const maxDate = new Date(today.getFullYear() + 2, today.getMonth(), today.getDate());

  const save = useMutation({
    mutationFn: () => {
      const req = { title: title.trim(), body: body.trim(), validUntil: validUntil ? toApiDate(validUntil) : null, isActive, displayOrder: existing?.displayOrder ?? 0 };
      return existing ? putAnnouncementMineId(existing.id!, req) : postAnnouncementMine(req);
    },
    onSuccess: () => {
      void refresh('promotions');
      router.back();
    },
    onError: (e) => toast.error(errorMessage(e, t)),
  });

  const submit = () => {
    setSubmitted(true);
    if (!title.trim() || !body.trim()) return;
    save.mutate();
  };

  return (
    <Screen title={existing ? t('editPromotion') : t('newPromotion')} scroll padding={16}>
      <View style={{ gap: 16 }}>
        <AppTextField label={t('title')} placeholder={t('promoTitleHint')} value={title} onChangeText={setTitle} error={submitted && !title.trim() ? t('required') : undefined} />
        <AppTextField
          label={t('promoDetails')}
          placeholder={t('promoDetailsHint')}
          value={body}
          onChangeText={setBody}
          multiline
          error={submitted && !body.trim() ? t('required') : undefined}
        />
        <DateTimeField
          mode="date"
          label={t('validUntilLabel')}
          value={validUntil}
          placeholder={t('noExpiry')}
          display={(d) => formatDate(d.toISOString())}
          onChange={setValidUntil}
          minimumDate={today}
          maximumDate={maxDate}
        />
        {validUntil ? (
          <PressScale onPress={() => setValidUntil(null)} accessibilityRole="button" style={{ alignSelf: 'flex-start', marginTop: -8, padding: 4 }}>
            <Text style={{ color: colors.textMuted, fontSize: 12 }}>{t('clearExpiry')}</Text>
          </PressScale>
        ) : null}
        <View className="flex-row items-center" style={{ gap: 12 }}>
          <Text style={{ flex: 1 }}>{t('visibleToCustomers')}</Text>
          <Switch value={isActive} onValueChange={setIsActive} accessibilityLabel={t('visibleToCustomers')} />
        </View>
        <AppButton text={existing ? t('saveChanges') : t('createLabel')} loading={save.isPending} onPress={submit} />
      </View>
    </Screen>
  );
}
