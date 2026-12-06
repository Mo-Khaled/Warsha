/**
 * Promotions: a round add button, one card per promotion (megaphone tile,
 * title, valid-until, active / hidden badge, details, edit and delete), and
 * the form with visibility as a switch row and save in the bottom bar. Logic
 * is the port of owner_promotions_screen.dart (delete asks first).
 */
import { useState } from 'react';
import { Switch, View } from 'react-native';
import { router, useLocalSearchParams } from 'expo-router';
import { useTranslation } from 'react-i18next';
import { useMutation } from '@tanstack/react-query';
import { deleteAnnouncementMineId, postAnnouncementMine, putAnnouncementMineId, useGetAnnouncementMine, type AnnouncementDto } from '@warsha/api';
import { AppButton, AppTextField, Badge, BottomActionBar, Card, DateTimeField, ErrorView, IconTile, ListGroup, ListRow, LoadingView, PressScale, QueryList, RoundButton, Screen, Text, toast } from '@/components/ui';
import { Eye, Megaphone, PencilSimple, Plus, Trash } from '@/components/ui/icons';
import { errorMessage } from '@/lib/errors';
import { refresh } from '@/lib/refresh';
import { useTheme } from '@/theme/ThemeProvider';
import { confirm, formatDate } from '@/features/customer/screens/shared';
import { toApiDate } from '@/features/customer/logic/bookings';

export function PromotionsScreen() {
  const { t } = useTranslation();
  const promotions = useGetAnnouncementMine();
  const remove = useMutation({
    mutationFn: (id: string) => deleteAnnouncementMineId(id),
    onSuccess: () => void refresh('promotions'),
    onError: (e) => toast.error(errorMessage(e, t)),
  });
  const add = () => router.push('/workshop/promotions/edit');

  return (
    <Screen title={t('promotionsTitle')} actions={<RoundButton icon={Plus} onPress={add} accessibilityLabel={t('newPromotion')} />}>
      <QueryList
        query={promotions}
        data={promotions.data}
        keyExtractor={(p) => p.id!}
        contentPadding={20}
        itemGap={12}
        empty={{ icon: Megaphone, message: t('noPromotions'), actionLabel: t('newPromotion'), actionIcon: Plus, onAction: add }}
        renderItem={({ item: p }) => (
          <PromotionCard
            promotion={p}
            onEdit={() => router.push({ pathname: '/workshop/promotions/edit', params: { id: p.id! } })}
            onDelete={() =>
              confirm({
                title: t('delete'),
                message: t('deletePromotionConfirm', { title: p.title }),
                confirmText: t('delete'),
                cancelText: t('cancel'),
                destructive: true,
                onConfirm: () => remove.mutate(p.id!),
              })
            }
          />
        )}
      />
    </Screen>
  );
}

function PromotionCard({ promotion: p, onEdit, onDelete }: { promotion: AnnouncementDto; onEdit: () => void; onDelete: () => void }) {
  const { t } = useTranslation();
  const { colors } = useTheme();
  return (
    <Card onPress={onEdit} accessibilityLabel={p.title ?? undefined}>
      <View className="flex-row items-center" style={{ gap: 12 }}>
        <IconTile icon={Megaphone} color={p.isActive ? colors.accent : undefined} />
        <View style={{ flex: 1, gap: 2 }}>
          <Text weight={700} style={{ fontSize: 16 }} numberOfLines={2}>
            {p.title}
          </Text>
          {p.validUntil ? (
            <Text style={{ color: colors.textSecondary, fontSize: 13 }}>{t('validUntilDate', { date: formatDate(p.validUntil) })}</Text>
          ) : null}
        </View>
        <Badge label={p.isActive ? t('active') : t('hiddenLabel')} tone={p.isActive ? 'success' : 'muted'} size="small" />
      </View>
      {p.body ? <Text style={{ fontSize: 15, lineHeight: 22, marginTop: 12, color: colors.textSecondary }}>{p.body}</Text> : null}
      <View className="flex-row" style={{ gap: 10, marginTop: 14 }}>
        <View style={{ flex: 1 }}>
          <AppButton variant="neutral" size="small" icon={PencilSimple} text={t('editLabel')} onPress={onEdit} />
        </View>
        <View style={{ flex: 1 }}>
          <AppButton variant="destructive" size="small" icon={Trash} text={t('delete')} onPress={onDelete} />
        </View>
      </View>
    </Card>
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
    <Screen
      title={existing ? t('editPromotion') : t('newPromotion')}
      scroll
      padding={20}
      footer={
        <BottomActionBar>
          <AppButton text={existing ? t('saveChanges') : t('createLabel')} loading={save.isPending} onPress={submit} />
        </BottomActionBar>
      }
    >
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
        <View style={{ gap: 6 }}>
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
            <PressScale haptic={false} onPress={() => setValidUntil(null)} accessibilityRole="button" style={{ alignSelf: 'flex-start', paddingVertical: 4 }}>
              <Text weight={600} style={{ color: colors.textSecondary, fontSize: 14, textDecorationLine: 'underline' }}>
                {t('clearExpiry')}
              </Text>
            </PressScale>
          ) : null}
        </View>
        <ListGroup>
          <ListRow
            icon={Eye}
            title={t('visibleToCustomers')}
            right={
              <Switch
                value={isActive}
                onValueChange={setIsActive}
                trackColor={{ true: colors.accent, false: colors.cardHighlightStrong }}
                accessibilityLabel={t('visibleToCustomers')}
              />
            }
          />
        </ListGroup>
      </View>
    </Screen>
  );
}
