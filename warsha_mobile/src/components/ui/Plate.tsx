/**
 * The real Egyptian plate: white body, black border, coloured band with
 * "EGYPT" / "مصر", digits on the left half and letters on the right. A plate
 * is a physical object, so it is never mirrored in RTL and keeps its real
 * colours in dark mode. Band colours come from the caller (PLATE_BAND_COLOR).
 */
import { useRef, useState } from 'react';
import { Pressable, TextInput, View, type TextInputInstance } from 'react-native';
import { localizeDigits } from '@/lib/locale';
import { fontFamily } from '@/theme/fonts';
import { Text } from './Text';

const INK = '#121212';
const PAPER = '#FFFFFF';
const CELL_BORDER = '#D2D2CD';
const HINT = '#767672';

const toArabicDigits = (s: string) => localizeDigits(s, 'ar');

/** Compact read-only plate for cards and headers. */
export function PlateBadge({ letters, numbers, bandColor, scale = 1 }: { letters: string; numbers: string; bandColor: string; scale?: number }) {
  const s = (n: number) => n * scale;
  const lettersSpaced = Array.from(letters.replace(/\s+/g, '')).join(' ');
  return (
    <View
      accessible
      accessibilityLabel={`${letters} ${numbers}`}
      style={{ direction: 'ltr', alignSelf: 'flex-start', borderWidth: s(2), borderColor: INK, borderRadius: s(8), backgroundColor: PAPER, overflow: 'hidden', minWidth: s(110) }}
    >
      <View style={{ flexDirection: 'row', justifyContent: 'space-between', backgroundColor: bandColor, paddingHorizontal: s(8), paddingVertical: s(1) }}>
        <Text weight={700} style={{ color: INK, fontSize: s(9), lineHeight: s(12) }} allowFontScaling={false}>
          EGYPT
        </Text>
        <Text weight={700} style={{ color: INK, fontSize: s(9), lineHeight: s(12) }} allowFontScaling={false}>
          مصر
        </Text>
      </View>
      <View style={{ flexDirection: 'row' }}>
        <View style={{ flexGrow: 1, alignItems: 'center', justifyContent: 'center', paddingVertical: s(3), paddingHorizontal: s(8) }}>
          <Text weight={700} numberOfLines={1} style={{ color: INK, fontSize: s(15), lineHeight: s(20) }} allowFontScaling={false}>
            {toArabicDigits(numbers.replace(/\s+/g, ''))}
          </Text>
        </View>
        <View style={{ width: s(2), backgroundColor: INK }} />
        <View style={{ flexGrow: 1, alignItems: 'center', justifyContent: 'center', paddingVertical: s(3), paddingHorizontal: s(8) }}>
          <Text weight={700} numberOfLines={1} style={{ color: INK, fontSize: s(15), lineHeight: s(20), writingDirection: 'rtl' }} allowFontScaling={false}>
            {lettersSpaced}
          </Text>
        </View>
      </View>
    </View>
  );
}

/**
 * Plate-shaped input: up to 3 letters and 4 digits, each in its own cell.
 * One hidden TextInput per half keeps the keyboard and paste simple.
 */
export function PlateInput({
  letters,
  numbers,
  onChangeLetters,
  onChangeNumbers,
  bandColor,
  lettersLabel,
  numbersLabel,
  error,
}: {
  letters: string;
  numbers: string;
  onChangeLetters: (v: string) => void;
  onChangeNumbers: (v: string) => void;
  bandColor: string;
  lettersLabel: string;
  numbersLabel: string;
  error?: boolean;
}) {
  const lettersRef = useRef<TextInputInstance>(null);
  const numbersRef = useRef<TextInputInstance>(null);
  const [focus, setFocus] = useState<'letters' | 'numbers' | null>(null);

  const half = (kind: 'letters' | 'numbers') => {
    const isLetters = kind === 'letters';
    const raw = (isLetters ? letters : numbers).replace(/\s+/g, '');
    const chars = Array.from(isLetters ? raw : toArabicDigits(raw));
    const count = isLetters ? 3 : 4;
    const active = focus === kind;
    const cursor = Math.min(chars.length, count - 1);
    // Letters fill from the right (Arabic reading order); digits from the left.
    const cells = Array.from({ length: count }, (_, i) => chars[i] ?? '');
    const ordered = isLetters ? [...cells].reverse() : cells;
    const ref = isLetters ? lettersRef : numbersRef;
    return (
      <Pressable
        onPress={() => ref.current?.focus()}
        accessibilityRole="none"
        style={{ flex: 1, alignItems: 'center', paddingTop: 10, paddingBottom: 6, paddingHorizontal: 6 }}
      >
        <View style={{ flexDirection: 'row', gap: 6 }}>
          {ordered.map((c, vi) => {
            const i = isLetters ? count - 1 - vi : vi;
            const current = active && i === cursor;
            return (
              <View
                key={vi}
                style={{ width: 30, height: 40, borderRadius: 8, borderWidth: current ? 2 : 1, borderColor: current ? INK : CELL_BORDER, alignItems: 'center', justifyContent: 'center' }}
              >
                <Text weight={700} allowFontScaling={false} style={{ color: INK, fontSize: 22, lineHeight: 28 }}>
                  {c}
                </Text>
              </View>
            );
          })}
        </View>
        <Text allowFontScaling={false} style={{ color: HINT, fontSize: 13, lineHeight: 18, marginTop: 4 }}>
          {isLetters ? lettersLabel : numbersLabel}
        </Text>
        <TextInput
          ref={ref}
          value={isLetters ? letters : numbers}
          onChangeText={isLetters ? onChangeLetters : onChangeNumbers}
          onFocus={() => setFocus(kind)}
          onBlur={() => setFocus(null)}
          maxLength={isLetters ? 5 : 4}
          keyboardType={isLetters ? 'default' : 'number-pad'}
          autoCorrect={false}
          autoCapitalize="none"
          caretHidden
          accessibilityLabel={isLetters ? lettersLabel : numbersLabel}
          style={{ position: 'absolute', inset: 0, opacity: 0.011, color: 'transparent', fontFamily: fontFamily(400) }}
        />
      </Pressable>
    );
  };

  return (
    <View style={{ direction: 'ltr', borderWidth: 2, borderColor: error ? '#C8231B' : INK, borderRadius: 14, backgroundColor: PAPER, overflow: 'hidden' }}>
      <View style={{ flexDirection: 'row', justifyContent: 'space-between', backgroundColor: bandColor, paddingHorizontal: 14, paddingVertical: 4 }}>
        <Text weight={700} allowFontScaling={false} style={{ color: INK, fontSize: 15, lineHeight: 20 }}>
          EGYPT
        </Text>
        <Text weight={700} allowFontScaling={false} style={{ color: INK, fontSize: 15, lineHeight: 20 }}>
          مصر
        </Text>
      </View>
      <View style={{ flexDirection: 'row' }}>
        {half('numbers')}
        <View style={{ width: 2, backgroundColor: INK }} />
        {half('letters')}
      </View>
    </View>
  );
}
