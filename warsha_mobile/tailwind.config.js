// Colour classes resolve to CSS variables set by ThemeProvider from src/theme/tokens.ts.
// Keep this list in sync with the token names (camelCase -> kebab-case).
const tokens = [
  'primary', 'primary-light', 'primary-dark', 'secondary', 'secondary-light',
  'background', 'surface', 'card', 'card-highlight',
  'text-primary', 'text-secondary', 'text-tertiary', 'text-muted', 'text-disabled',
  'divider', 'border', 'glow-blue', 'glow-blue-dim',
  'gradient-top', 'gradient-mid', 'gradient-bottom', 'grid-dot', 'shadow',
  'success', 'warning', 'error', 'info', 'amber', 'purple',
  'pending-amber', 'pending-background',
  'status-pending', 'status-confirmed', 'status-cancelled', 'status-rejected',
  'status-completed', 'status-in-progress', 'status-waiting',
];

/** @type {import('tailwindcss').Config} */
module.exports = {
  content: ['./src/**/*.{ts,tsx}'],
  presets: [require('nativewind/preset')],
  theme: {
    extend: {
      colors: Object.fromEntries(tokens.map((t) => [t, `var(--color-${t})`])),
      borderRadius: {
        card: '16px',
        control: '12px',
      },
    },
  },
  plugins: [],
};
