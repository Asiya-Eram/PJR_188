/** @type {import('tailwindcss').Config} */
// Every colour is a CSS variable (see src/index.css) so the whole UI re-themes at runtime.
const c = (name) => `rgb(var(--${name}) / <alpha-value>)`

export default {
  content: ['./index.html', './src/**/*.{js,jsx}'],
  theme: {
    extend: {
      colors: {
        paper: c('paper'),
        surface: c('surface'),
        ink: { DEFAULT: c('ink'), soft: c('ink-soft'), mute: c('ink-mute') },
        // Primary brand scale: 50 is a faint tint, 600 is the action colour, 800 is strong text on a tint
        board: {
          50: c('board-50'),
          100: c('board-100'),
          200: c('board-200'),
          600: c('board-600'),
          700: c('board-700'),
          800: c('board-800'),
        },
        accent: c('accent'),
        onprimary: c('on-primary'),
        mark: { DEFAULT: c('mark'), soft: c('mark-soft') },
        rule: c('rule'),
        alert: { DEFAULT: c('alert'), soft: c('alert-soft') },
      },
      fontFamily: {
        sans: ['"Bricolage Grotesque Variable"', 'ui-sans-serif', 'system-ui', 'sans-serif'],
        serif: ['"Source Serif 4 Variable"', 'Georgia', 'Cambria', 'serif'],
      },
    },
  },
  plugins: [],
}
