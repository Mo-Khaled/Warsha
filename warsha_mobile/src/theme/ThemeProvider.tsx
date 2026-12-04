/**
 * Light/dark theme. Port of WarshaThemeScope + AppTheme from the Flutter app.
 *
 * The chosen mode (light / dark / system) is saved under the `theme_mode` pref.
 * Colour tokens are exposed two ways:
 * - as CSS variables on the root view, so NativeWind classes like `bg-card` work;
 * - as raw values from `useTheme().colors`, for SVG, icons and native props.
 */
import { createContext, useContext, useMemo, useState, type ReactNode } from 'react';
import { useColorScheme, View } from 'react-native';
import { vars } from 'nativewind';
import { DarkTheme, DefaultTheme, ThemeProvider as NavThemeProvider } from 'expo-router';
import { prefs, PrefKey } from '@/lib/storage';
import { colors, cssVarName, rgbTriplet, type ColorScheme, type ColorToken } from './tokens';

export type ThemeMode = 'light' | 'dark' | 'system';

interface ThemeValue {
  mode: ThemeMode;
  scheme: ColorScheme;
  colors: Record<ColorToken, string>;
  setMode(mode: ThemeMode): void;
}

const ThemeContext = createContext<ThemeValue | null>(null);

const toVars = (scheme: ColorScheme) =>
  vars(Object.fromEntries(Object.entries(colors[scheme]).map(([k, v]) => [cssVarName(k), rgbTriplet(v)])));

const cssVars = { light: toVars('light'), dark: toVars('dark') };

function savedMode(): ThemeMode {
  const v = prefs.get(PrefKey.themeMode);
  return v === 'light' || v === 'dark' ? v : 'system';
}

export function ThemeProvider({ children }: { children: ReactNode }) {
  const system = useColorScheme();
  const [mode, setModeState] = useState<ThemeMode>(savedMode);
  const scheme: ColorScheme = mode === 'system' ? (system === 'dark' ? 'dark' : 'light') : mode;

  const value = useMemo<ThemeValue>(
    () => ({
      mode,
      scheme,
      colors: colors[scheme],
      setMode: (m) => {
        prefs.set(PrefKey.themeMode, m);
        setModeState(m);
      },
    }),
    [mode, scheme],
  );

  const c = colors[scheme];
  const navTheme = useMemo(() => {
    const base = scheme === 'dark' ? DarkTheme : DefaultTheme;
    return {
      ...base,
      colors: {
        ...base.colors,
        primary: c.primary,
        background: c.background,
        card: c.surface,
        text: c.textPrimary,
        border: c.divider,
      },
    };
  }, [scheme, c]);

  return (
    <ThemeContext.Provider value={value}>
      <NavThemeProvider value={navTheme}>
        <View style={[{ flex: 1, backgroundColor: c.background }, cssVars[scheme]]}>{children}</View>
      </NavThemeProvider>
    </ThemeContext.Provider>
  );
}

export function useTheme(): ThemeValue {
  const ctx = useContext(ThemeContext);
  if (!ctx) throw new Error('useTheme must be used inside ThemeProvider');
  return ctx;
}
