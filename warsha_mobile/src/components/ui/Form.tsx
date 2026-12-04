/**
 * Plain form and list primitives used by the logic-first screen ports.
 * Deliberately unstyled beyond the theme tokens: the visual redesign will
 * replace these looks without changing their props.
 */
import { useMemo, useState, type ReactNode } from 'react';
import { FlatList, I18nManager, Modal, Platform, Pressable, RefreshControl, View, type ListRenderItem } from 'react-native';
import DateTimePicker from '@react-native-community/datetimepicker';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import { useTranslation } from 'react-i18next';
import { MaterialIcons } from '@expo/vector-icons';
import type { UseQueryResult } from '@tanstack/react-query';
import { useTheme } from '@/theme/ThemeProvider';
import { withAlpha } from '@/theme/color';
import { AppTextField } from './AppTextField';
import { PressScale } from './PressScale';
import { EmptyState, ErrorView, SkeletonList, type IconName } from './States';
import { Text } from './Text';
import { TireLoadingIndicator } from './TireLoadingIndicator';

export function Card({ children, onPress, style }: { children: ReactNode; onPress?: () => void; style?: object }) {
  const { colors } = useTheme();
  const body = (
    <View style={[{ backgroundColor: colors.card, borderRadius: 16, borderWidth: 1, borderColor: colors.border, padding: 16 }, style]}>
      {children}
    </View>
  );
  return onPress ? (
    <PressScale profile="card" onPress={onPress}>
      {body}
    </PressScale>
  ) : (
    body
  );
}

/** Label/value line for detail screens. */
export function InfoRow({ icon, label, value }: { icon?: IconName; label: string; value?: ReactNode }) {
  const { colors } = useTheme();
  if (value == null || value === '') return null;
  return (
    <View className="flex-row items-start" style={{ gap: 10, paddingVertical: 6 }}>
      {icon ? <MaterialIcons name={icon} size={18} color={colors.textTertiary} style={{ marginTop: 2 }} /> : null}
      <Text style={{ color: colors.textMuted, minWidth: 96 }}>{label}</Text>
      <View style={{ flex: 1 }}>{typeof value === 'string' ? <Text weight={600}>{value}</Text> : value}</View>
    </View>
  );
}

/** Tappable settings-style row. */
export function ListRow({
  icon,
  title,
  subtitle,
  onPress,
  danger,
  right,
}: {
  icon?: IconName;
  title: string;
  subtitle?: string;
  onPress?: () => void;
  danger?: boolean;
  right?: ReactNode;
}) {
  const { colors } = useTheme();
  const color = danger ? colors.error : colors.textPrimary;
  return (
    <PressScale onPress={onPress} disabled={!onPress} profile="card" accessibilityLabel={title}>
      <View className="flex-row items-center" style={{ gap: 12, paddingVertical: 14, paddingHorizontal: 4 }}>
        {icon ? <MaterialIcons name={icon} size={22} color={danger ? colors.error : colors.textSecondary} /> : null}
        <View style={{ flex: 1 }}>
          <Text weight={600} style={{ color }}>
            {title}
          </Text>
          {subtitle ? <Text style={{ color: colors.textMuted, fontSize: 12, marginTop: 2 }}>{subtitle}</Text> : null}
        </View>
        {right ?? (onPress ? <MaterialIcons name="chevron-right" size={22} color={colors.textTertiary} style={{ transform: [{ scaleX: I18nManager.isRTL ? -1 : 1 }] }} /> : null)}
      </View>
    </PressScale>
  );
}

export function Chip({ label, selected, onPress, icon }: { label: string; selected?: boolean; onPress?: () => void; icon?: IconName }) {
  const { colors } = useTheme();
  return (
    <PressScale
      onPress={onPress}
      accessibilityRole="button"
      accessibilityState={{ selected: !!selected }}
      style={{
        flexDirection: 'row',
        alignItems: 'center',
        gap: 6,
        paddingHorizontal: 14,
        paddingVertical: 8,
        borderRadius: 20,
        borderWidth: 1,
        borderColor: selected ? colors.primary : colors.border,
        backgroundColor: selected ? withAlpha(colors.primary, 0.15) : colors.card,
      }}
    >
      {icon ? <MaterialIcons name={icon} size={16} color={selected ? colors.primary : colors.textSecondary} /> : null}
      <Text weight={600} style={{ fontSize: 13, color: selected ? colors.primary : colors.textSecondary }}>
        {label}
      </Text>
    </PressScale>
  );
}

export function FieldError({ message }: { message?: string | null }) {
  const { colors } = useTheme();
  if (!message) return null;
  return <Text style={{ color: colors.error, fontSize: 12, marginTop: 6 }}>{message}</Text>;
}

/** A field-looking button that shows the current value or a placeholder. */
function FieldButton({
  label,
  value,
  placeholder,
  error,
  disabled,
  icon,
  onPress,
}: {
  label: string;
  value?: string | null;
  placeholder?: string;
  error?: string | null;
  disabled?: boolean;
  icon?: IconName;
  onPress: () => void;
}) {
  const { colors } = useTheme();
  return (
    <View>
      <Pressable
        onPress={onPress}
        disabled={disabled}
        accessibilityRole="button"
        accessibilityLabel={label}
        accessibilityHint={value ?? placeholder}
        style={{
          minHeight: 56,
          borderRadius: 12,
          borderWidth: 1,
          borderColor: error ? colors.error : colors.border,
          backgroundColor: colors.card,
          paddingHorizontal: 14,
          paddingVertical: 8,
          justifyContent: 'center',
          opacity: disabled ? 0.5 : 1,
        }}
      >
        <View className="flex-row items-center" style={{ gap: 10 }}>
          {icon ? <MaterialIcons name={icon} size={20} color={colors.textSecondary} /> : null}
          <View style={{ flex: 1 }}>
            <Text style={{ color: colors.textMuted, fontSize: 12 }}>{label}</Text>
            <Text weight={value ? 600 : 400} style={{ color: value ? colors.textPrimary : colors.textTertiary, marginTop: 2 }}>
              {value || placeholder || '—'}
            </Text>
          </View>
          <MaterialIcons name="expand-more" size={22} color={colors.textTertiary} />
        </View>
      </Pressable>
      <FieldError message={error} />
    </View>
  );
}

export interface SelectOption<T extends string | number = string> {
  value: T;
  label: string;
  subtitle?: string;
  left?: ReactNode;
}

/** Replaces DarkDropdownMenu and the searchable picker sheets. */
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
  icon?: IconName;
}) {
  const [open, setOpen] = useState(false);
  const [query, setQuery] = useState('');
  const { colors } = useTheme();
  const { t } = useTranslation();
  const insets = useSafeAreaInsets();
  const selected = options.find((o) => o.value === value);
  const filtered = useMemo(() => {
    const q = query.trim().toLowerCase();
    return q ? options.filter((o) => o.label.toLowerCase().includes(q)) : options;
  }, [options, query]);

  return (
    <>
      <FieldButton label={label} value={selected?.label} placeholder={placeholder} error={error} disabled={disabled} icon={icon} onPress={() => setOpen(true)} />
      <Modal visible={open} animationType="slide" transparent onRequestClose={() => setOpen(false)}>
        <Pressable style={{ flex: 1, backgroundColor: 'rgba(0,0,0,0.4)' }} onPress={() => setOpen(false)} accessibilityLabel={t('cancel')} />
        <View style={{ maxHeight: '75%', backgroundColor: colors.background, borderTopLeftRadius: 20, borderTopRightRadius: 20, paddingTop: 12, paddingBottom: insets.bottom }}>
          <Text variant="titleMedium" weight={700} style={{ paddingHorizontal: 20, paddingBottom: 8 }}>
            {label}
          </Text>
          {searchable ? (
            <View style={{ paddingHorizontal: 16, paddingBottom: 8 }}>
              <AppTextField label={t('search')} value={query} onChangeText={setQuery} autoCorrect={false} />
            </View>
          ) : null}
          <FlatList
            data={filtered}
            keyExtractor={(o) => String(o.value)}
            keyboardShouldPersistTaps="handled"
            renderItem={({ item }) => (
              <Pressable
                onPress={() => {
                  onChange(item.value);
                  setOpen(false);
                  setQuery('');
                }}
                accessibilityRole="button"
                accessibilityState={{ selected: item.value === value }}
                style={{ flexDirection: 'row', alignItems: 'center', gap: 12, paddingHorizontal: 20, paddingVertical: 14 }}
              >
                {item.left}
                <View style={{ flex: 1 }}>
                  <Text weight={item.value === value ? 700 : 400}>{item.label}</Text>
                  {item.subtitle ? <Text style={{ color: colors.textMuted, fontSize: 12 }}>{item.subtitle}</Text> : null}
                </View>
                {item.value === value ? <MaterialIcons name="check" size={20} color={colors.primary} /> : null}
              </Pressable>
            )}
            ListEmptyComponent={<Text style={{ padding: 20, color: colors.textMuted }}>{t('noMatches')}</Text>}
          />
        </View>
      </Modal>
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
}) {
  const [open, setOpen] = useState(false);
  const { scheme } = useTheme();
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
  return (
    <>
      <FieldButton
        label={label}
        value={value ? display(value) : null}
        placeholder={placeholder}
        error={error}
        icon={mode === 'date' ? 'calendar-today' : 'access-time'}
        onPress={() => {
          if (!value) onChange(minimumDate ?? new Date());
          setOpen(true);
        }}
      />
      {open && Platform.OS === 'android' ? picker : null}
      {Platform.OS === 'ios' ? (
        <Modal visible={open} transparent animationType="slide" onRequestClose={() => setOpen(false)}>
          <Pressable style={{ flex: 1 }} onPress={() => setOpen(false)} />
          <IosPickerSheet onDone={() => setOpen(false)} doneLabel={t('done')}>
            {picker}
          </IosPickerSheet>
        </Modal>
      ) : null}
    </>
  );
}

function IosPickerSheet({ children, onDone, doneLabel }: { children: ReactNode; onDone: () => void; doneLabel: string }) {
  const { colors } = useTheme();
  const insets = useSafeAreaInsets();
  return (
    <View style={{ backgroundColor: colors.card, paddingBottom: insets.bottom, borderTopLeftRadius: 20, borderTopRightRadius: 20 }}>
      <Pressable onPress={onDone} accessibilityRole="button" style={{ alignSelf: 'flex-end', padding: 16 }}>
        <Text weight={700} style={{ color: colors.primary }}>
          {doneLabel}
        </Text>
      </Pressable>
      {children}
    </View>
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
 * pull to refresh. Replaces the per-screen BlocBuilder switches.
 */
export function QueryList<T>({
  query,
  data,
  renderItem,
  keyExtractor,
  empty,
  header,
  contentPadding = 16,
  bottomInset = 0,
}: {
  query: Pick<UseQueryResult<unknown>, 'isPending' | 'isError' | 'error' | 'refetch' | 'isRefetching'>;
  data: T[] | undefined;
  renderItem: ListRenderItem<T>;
  keyExtractor: (item: T) => string;
  empty: { icon: IconName; message: string; actionLabel?: string; onAction?: () => void };
  header?: ReactNode;
  contentPadding?: number;
  bottomInset?: number;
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
      ItemSeparatorComponent={() => <View style={{ height: 12 }} />}
      contentContainerStyle={{ padding: contentPadding, paddingBottom: contentPadding + bottomInset, flexGrow: 1 }}
      ListEmptyComponent={<EmptyState {...empty} />}
      refreshControl={<RefreshControl refreshing={query.isRefetching} onRefresh={() => void query.refetch()} tintColor={colors.primary} />}
    />
  );
}

/** Two-to-four option toggle (language, theme). */
export function Segmented({ options, value, onChange }: { options: [string, string][]; value: string; onChange: (v: string) => void }) {
  const { colors } = useTheme();
  return (
    <View className="flex-row" style={{ backgroundColor: colors.card, borderRadius: 12, borderWidth: 1, borderColor: colors.border, padding: 4 }}>
      {options.map(([key, label]) => {
        const active = key === value;
        return (
          <PressScale
            key={key}
            onPress={() => onChange(key)}
            accessibilityRole="radio"
            accessibilityState={{ selected: active }}
            style={{ flex: 1, paddingVertical: 10, borderRadius: 9, alignItems: 'center', backgroundColor: active ? colors.primary : 'transparent' }}
          >
            <Text weight={600} style={{ color: active ? '#FFFFFF' : colors.textSecondary }}>
              {label}
            </Text>
          </PressScale>
        );
      })}
    </View>
  );
}
