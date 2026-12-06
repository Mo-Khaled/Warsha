/**
 * Form fields beyond the text field (select, date/time) and the query-driven
 * list. Cards, rows and chips live in Surfaces.tsx and Controls.tsx.
 */
import { useMemo, useState, type ReactNode } from 'react';
import { FlatList, Platform, Pressable, RefreshControl, View, type ListRenderItem } from 'react-native';
import DateTimePicker from '@react-native-community/datetimepicker';
import { useTranslation } from 'react-i18next';
import type { UseQueryResult } from '@tanstack/react-query';
import { useTheme } from '@/theme/ThemeProvider';
import { AppButton } from './AppButton';
import { AppTextField } from './AppTextField';
import { Icon, type AppIcon } from './Icon';
import { CalendarBlank, CaretDown, Check, Clock, MagnifyingGlass, WarningCircle } from './icons';
import { BottomSheet } from './Sheet';
import { EmptyState, ErrorView, SkeletonList } from './States';
import { Text } from './Text';
import { TireLoadingIndicator } from './TireLoadingIndicator';

export function FieldError({ message }: { message?: string | null }) {
  const { colors } = useTheme();
  if (!message) return null;
  return (
    <View className="flex-row items-center" style={{ gap: 6, marginTop: 8 }} accessibilityLiveRegion="polite">
      <Icon icon={WarningCircle} size={16} color={colors.error} weight="fill" />
      <Text style={{ color: colors.error, flex: 1, fontSize: 13, lineHeight: 18 }}>{message}</Text>
    </View>
  );
}

/** A field-looking button that shows the current value or a placeholder. */
export function FieldButton({
  label,
  value,
  placeholder,
  error,
  disabled,
  icon,
  leading,
  onPress,
}: {
  label: string;
  value?: string | null;
  placeholder?: string;
  error?: string | null;
  disabled?: boolean;
  icon?: AppIcon;
  /** Shown before the value instead of `icon` (e.g. the selected option's logo or swatch). */
  leading?: ReactNode;
  onPress: () => void;
}) {
  const { colors } = useTheme();
  return (
    <View style={{ gap: 8 }}>
      <Text variant="subhead" weight={600} style={{ color: disabled ? colors.textMuted : colors.textSecondary }}>
        {label}
      </Text>
      <Pressable
        onPress={onPress}
        disabled={disabled}
        accessibilityRole="button"
        accessibilityLabel={label}
        accessibilityHint={value ?? placeholder}
        style={{
          minHeight: 52,
          borderRadius: 14,
          borderWidth: error ? 1.5 : 1,
          borderColor: error ? colors.error : colors.border,
          backgroundColor: disabled ? colors.cardHighlight : colors.card,
          paddingHorizontal: 16,
          flexDirection: 'row',
          alignItems: 'center',
          gap: 12,
        }}
      >
        {leading ?? (icon ? <Icon icon={icon} size={20} color={colors.textTertiary} /> : null)}
        <Text numberOfLines={1} style={{ flex: 1, fontSize: 17, lineHeight: 24, color: value ? (disabled ? colors.textMuted : colors.textPrimary) : colors.textTertiary }}>
          {value || placeholder || '—'}
        </Text>
        <Icon icon={CaretDown} size={18} color={colors.textSecondary} weight="bold" />
      </Pressable>
      {error ? <FieldError message={error} /> : null}
    </View>
  );
}

export interface SelectOption<T extends string | number = string> {
  value: T;
  label: string;
  subtitle?: string;
  left?: ReactNode;
}

/** Field that opens a bottom sheet of options (optionally searchable). */
export function SelectField<T extends string | number = string>({
  label,
  value,
  options,
  onChange,
  placeholder,
  error,
  disabled,
  searchable,
  icon,
}: {
  label: string;
  value: T | null | undefined;
  options: SelectOption<T>[];
  onChange: (value: T) => void;
  placeholder?: string;
  error?: string | null;
  disabled?: boolean;
  searchable?: boolean;
  icon?: AppIcon;
}) {
  const [open, setOpen] = useState(false);
  const [query, setQuery] = useState('');
  const { colors } = useTheme();
  const { t } = useTranslation();
  const selected = options.find((o) => o.value === value);
  const filtered = useMemo(() => {
    const q = query.trim().toLowerCase();
    return q ? options.filter((o) => o.label.toLowerCase().includes(q)) : options;
  }, [options, query]);
  const close = () => {
    setOpen(false);
    setQuery('');
  };

  return (
    <>
      <FieldButton label={label} value={selected?.label} placeholder={placeholder} error={error} disabled={disabled} icon={icon} leading={selected?.left} onPress={() => setOpen(true)} />
      <BottomSheet visible={open} onClose={close} title={label} flush>
        {searchable ? (
          <View style={{ paddingHorizontal: 24, paddingBottom: 8 }}>
            <AppTextField icon={MagnifyingGlass} placeholder={t('search')} value={query} onChangeText={setQuery} autoCorrect={false} />
          </View>
        ) : null}
        <FlatList
          data={filtered}
          keyExtractor={(o) => String(o.value)}
          keyboardShouldPersistTaps="handled"
          style={{ flexGrow: 0 }}
          ItemSeparatorComponent={() => <View style={{ height: 1, backgroundColor: colors.divider, marginHorizontal: 24 }} />}
          renderItem={({ item }) => {
            const active = item.value === value;
            return (
              <Pressable
                onPress={() => {
                  onChange(item.value);
                  close();
                }}
                accessibilityRole="radio"
                accessibilityState={{ selected: active }}
                style={{ flexDirection: 'row', alignItems: 'center', gap: 12, paddingHorizontal: 24, minHeight: 56, paddingVertical: 10 }}
              >
                {item.left}
                <View style={{ flex: 1 }}>
                  <Text weight={active ? 600 : 400} style={{ fontSize: 17 }}>
                    {item.label}
                  </Text>
                  {item.subtitle ? <Text style={{ color: colors.textSecondary, fontSize: 14 }}>{item.subtitle}</Text> : null}
                </View>
                {active ? <Icon icon={Check} size={20} color={colors.textPrimary} weight="bold" /> : null}
              </Pressable>
            );
          }}
          ListEmptyComponent={<Text style={{ padding: 24, color: colors.textSecondary }}>{t('noMatches')}</Text>}
        />
      </BottomSheet>
    </>
  );
}

/** Date or time field backed by the native picker. */
export function DateTimeField({
  mode,
  label,
  value,
  onChange,
  display,
  placeholder,
  error,
  minimumDate,
  maximumDate,
  compact,
}: {
  mode: 'date' | 'time';
  label: string;
  value: Date | null;
  onChange: (d: Date) => void;
  display: (d: Date) => string;
  placeholder?: string;
  error?: string | null;
  minimumDate?: Date;
  maximumDate?: Date;
  /** A small pill showing only the value (the label is for accessibility and the sheet title). */
  compact?: boolean;
}) {
  const [open, setOpen] = useState(false);
  const { scheme, colors } = useTheme();
  const { t, i18n } = useTranslation();
  const picker = (
    <DateTimePicker
      mode={mode}
      value={value ?? minimumDate ?? new Date()}
      minimumDate={minimumDate}
      maximumDate={maximumDate}
      locale={i18n.language}
      themeVariant={scheme}
      display={Platform.OS === 'ios' ? 'spinner' : 'default'}
      onChange={(event, d) => {
        if (Platform.OS === 'android') setOpen(false);
        if (event.type === 'set' && d) onChange(d);
      }}
    />
  );
  const show = () => {
    if (!value) onChange(minimumDate ?? new Date());
    setOpen(true);
  };
  return (
    <>
      {compact ? (
        <Pressable onPress={show} accessibilityRole="button" accessibilityLabel={`${label}${value ? `, ${display(value)}` : ''}`}>
          {({ pressed }) => (
            <View style={{ paddingHorizontal: 12, paddingVertical: 7, borderRadius: 999, backgroundColor: colors.cardHighlight, opacity: pressed ? 0.6 : 1 }}>
              <Text weight={600} style={{ fontSize: 15, fontVariant: ['tabular-nums'] }} numberOfLines={1}>
                {value ? display(value) : (placeholder ?? '--:--')}
              </Text>
            </View>
          )}
        </Pressable>
      ) : (
        <FieldButton label={label} value={value ? display(value) : null} placeholder={placeholder} error={error} icon={mode === 'date' ? CalendarBlank : Clock} onPress={show} />
      )}
      {open && Platform.OS === 'android' ? picker : null}
      {Platform.OS === 'ios' ? (
        <BottomSheet visible={open} onClose={() => setOpen(false)} title={label}>
          <View style={{ alignItems: 'center' }}>{picker}</View>
          <AppButton text={t('done')} onPress={() => setOpen(false)} />
        </BottomSheet>
      ) : null}
    </>
  );
}

export function LoadingView() {
  return (
    <View style={{ flex: 1, alignItems: 'center', justifyContent: 'center', padding: 24 }}>
      <TireLoadingIndicator />
    </View>
  );
}

/**
 * Renders a query's loading / error / empty / data states for a list, with
 * pull to refresh.
 */
export function QueryList<T>({
  query,
  data,
  renderItem,
  keyExtractor,
  empty,
  header,
  footer,
  contentPadding = 20,
  bottomInset = 0,
  itemGap = 10,
}: {
  query: Pick<UseQueryResult<unknown>, 'isPending' | 'isError' | 'error' | 'refetch' | 'isRefetching'>;
  data: T[] | undefined;
  renderItem: ListRenderItem<T>;
  keyExtractor: (item: T) => string;
  empty: { icon: AppIcon; title?: string; message: string; actionLabel?: string; actionIcon?: AppIcon; onAction?: () => void };
  header?: ReactNode;
  /** Shown after the items (not when the list is empty). */
  footer?: ReactNode;
  contentPadding?: number;
  bottomInset?: number;
  /** Space between items; 0 for rows grouped into one card. */
  itemGap?: number;
}) {
  const { colors } = useTheme();
  if (query.isPending) {
    return (
      <View style={{ padding: contentPadding }}>
        {header}
        <SkeletonList />
      </View>
    );
  }
  if (query.isError) return <ErrorView error={query.error} onRetry={() => void query.refetch()} />;
  return (
    <FlatList
      data={data ?? []}
      renderItem={renderItem}
      keyExtractor={keyExtractor}
      ListHeaderComponent={header ? <>{header}</> : undefined}
      ListFooterComponent={footer && (data ?? []).length > 0 ? <View style={{ marginTop: 10 }}>{footer}</View> : undefined}
      ItemSeparatorComponent={itemGap ? () => <View style={{ height: itemGap }} /> : undefined}
      contentContainerStyle={{ padding: contentPadding, paddingBottom: contentPadding + bottomInset, flexGrow: 1 }}
      ListEmptyComponent={<EmptyState {...empty} />}
      refreshControl={<RefreshControl refreshing={query.isRefetching} onRefresh={() => void query.refetch()} tintColor={colors.textSecondary} />}
    />
  );
}
