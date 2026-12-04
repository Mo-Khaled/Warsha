// Colour classes resolve to CSS variables that ThemeProvider sets from
// src/theme/tokens.ts as "R G B" triplets, so opacity modifiers work
// (bg-primary/10). Keep this list in sync with the token names
// (camelCase -> kebab-case).
const tokens = [
  // identity
  'background', 'surface', 'card', 'card-highlight', 'card-highlight-strong',
  'text-primary', 'text-secondary', 'text-tertiary', 'text-muted',
  'border', 'divider', 'primary', 'on-primary', 'error', 'error-bg',
  'accent', 'on-accent', 'success', 'warning',
  // semantic aliases
  'info',
  'status-in-progress', 'status-confirmed', 'status-completed',
  'status-pending', 'status-waiting', 'status-cancelled', 'status-rejected',
  // legacy names, monochrome until each screen is restyled
  'primary-light', 'primary-dark', 'secondary', 'secondary-light',
  'glow-blue', 'glow-blue-dim', 'gradient-top', 'gradient-mid', 'gradient-bottom',
  'grid-dot', 'text-disabled', 'amber', 'purple', 'pending-amber', 'pending-background',
];

/** @type {import('tailwindcss').Config} */
module.exports = {
  content: ['./src/**/*.{ts,tsx}'],
  presets: [require('nativewind/preset')],
  theme: {
    extend: {
      colors: Object.fromEntries(tokens.map((t) => [t, `rgb(var(--color-${t}) / <alpha-value>)`])),
      borderRadius: {
        input: '14px',
        card: '22px',
        button: '25px',
        sheet: '28px',
        // legacy: inputs and buttons before the redesign
        control: '12px',
      },
      spacing: {
        screen: '20px',
      },
    },
  },
  plugins: [],
};
