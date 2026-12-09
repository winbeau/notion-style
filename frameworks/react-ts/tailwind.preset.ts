import type { Config } from 'tailwindcss'

/**
 * Reusable Tailwind v3.4 Preset for Notion-Style React-TS & Vue-TS apps.
 * Pair with `core/generated/tokens.css`.
 */
export const notionTailwindPreset: Partial<Config> = {
  darkMode: ['class'],
  theme: {
    extend: {
      colors: {
        bg: 'var(--color-bg)',
        'bg-subtle': 'var(--color-bg-subtle)',
        'bg-hover': 'var(--color-bg-hover)',
        'bg-elevated': 'var(--color-bg-elevated)',
        text: 'var(--color-text)',
        'text-muted': 'var(--color-text-muted)',
        'text-faint': 'var(--color-text-faint)',
        'border-subtle': 'var(--color-border)',
        'border-strong': 'var(--color-border-strong)',
        'border-control': 'var(--color-border-control)',
        link: 'var(--color-link)',
        interaction: {
          hover: 'var(--interaction-hover)',
          selected: 'var(--interaction-selected)',
          pressed: 'var(--interaction-pressed)',
        },
        'focus-ring': 'var(--focus-ring)',
        brand: {
          DEFAULT: 'var(--color-primary)',
          hover: 'var(--color-primary-hover)',
          fg: 'var(--color-primary-fg)',
        },
        cat: {
          research: 'var(--cat-research)',
          course: 'var(--cat-course)',
          recommend: 'var(--cat-recommend)',
          competition: 'var(--cat-competition)',
          kaggle: 'var(--cat-kaggle)',
          tools: 'var(--cat-tools)',
          life: 'var(--cat-life)',
        },
        // Label colour on the tinted `tag-*` background (≥ 4.5:1)
        'cat-text': {
          research: 'var(--cat-research-text)',
          course: 'var(--cat-course-text)',
          recommend: 'var(--cat-recommend-text)',
          competition: 'var(--cat-competition-text)',
          kaggle: 'var(--cat-kaggle-text)',
          tools: 'var(--cat-tools-text)',
          life: 'var(--cat-life-text)',
        },
        chart: {
          primary: 'var(--chart-primary)',
          secondary: 'var(--chart-secondary)',
          grid: 'var(--chart-grid)',
          1: 'var(--chart-1)',
          2: 'var(--chart-2)',
          3: 'var(--chart-3)',
          4: 'var(--chart-4)',
          5: 'var(--chart-5)',
          6: 'var(--chart-6)',
          7: 'var(--chart-7)',
        },
        tag: {
          research: 'var(--tag-research-bg)',
          course: 'var(--tag-course-bg)',
          recommend: 'var(--tag-recommend-bg)',
          competition: 'var(--tag-competition-bg)',
          kaggle: 'var(--tag-kaggle-bg)',
          tools: 'var(--tag-tools-bg)',
          life: 'var(--tag-life-bg)',
        },
        status: {
          'success-fg': 'var(--status-success-fg)',
          'success-bg': 'var(--status-success-bg)',
          'success-border': 'var(--status-success-border)',
          'warning-fg': 'var(--status-warning-fg)',
          'warning-bg': 'var(--status-warning-bg)',
          'warning-border': 'var(--status-warning-border)',
          'danger-fg': 'var(--status-danger-fg)',
          'danger-bg': 'var(--status-danger-bg)',
          'danger-border': 'var(--status-danger-border)',
          'info-fg': 'var(--status-info-fg)',
          'info-bg': 'var(--status-info-bg)',
          'info-border': 'var(--status-info-border)',
          'neutral-fg': 'var(--status-neutral-fg)',
          'neutral-bg': 'var(--status-neutral-bg)',
          'neutral-border': 'var(--status-neutral-border)',
        },
        // shadcn/ui HSL semantic slots
        border: 'hsl(var(--border) / <alpha-value>)',
        input: 'hsl(var(--input) / <alpha-value>)',
        ring: 'hsl(var(--ring) / <alpha-value>)',
        background: 'hsl(var(--background) / <alpha-value>)',
        foreground: 'hsl(var(--foreground) / <alpha-value>)',
        primary: {
          DEFAULT: 'hsl(var(--primary) / <alpha-value>)',
          foreground: 'hsl(var(--primary-foreground) / <alpha-value>)',
        },
        secondary: {
          DEFAULT: 'hsl(var(--secondary) / <alpha-value>)',
          foreground: 'hsl(var(--secondary-foreground) / <alpha-value>)',
        },
        destructive: {
          DEFAULT: 'hsl(var(--destructive) / <alpha-value>)',
          foreground: 'hsl(var(--destructive-foreground) / <alpha-value>)',
        },
        muted: {
          DEFAULT: 'hsl(var(--muted) / <alpha-value>)',
          foreground: 'hsl(var(--muted-foreground) / <alpha-value>)',
        },
        accent: {
          DEFAULT: 'hsl(var(--accent) / <alpha-value>)',
          foreground: 'hsl(var(--accent-foreground) / <alpha-value>)',
        },
        popover: {
          DEFAULT: 'hsl(var(--popover) / <alpha-value>)',
          foreground: 'hsl(var(--popover-foreground) / <alpha-value>)',
        },
        card: {
          DEFAULT: 'hsl(var(--card) / <alpha-value>)',
          foreground: 'hsl(var(--card-foreground) / <alpha-value>)',
        },
      },
      fontFamily: {
        sans: ['var(--font-sans)'],
        serif: ['var(--font-serif)'],
        mono: ['var(--font-mono)'],
      },
      borderRadius: {
        xs: 'var(--radius-xs)',
        sm: 'var(--radius-sm)',
        md: 'var(--radius-md)',
        lg: 'var(--radius-lg)',
        xl: 'var(--radius-xl)',
      },
      boxShadow: {
        card: 'var(--shadow-card)',
        panel: 'var(--shadow-panel)',
        dialog: 'var(--shadow-dialog)',
      },
      fontSize: {
        display: 'var(--font-size-display)',
        title: 'var(--font-size-title)',
        headline: 'var(--font-size-headline)',
        body: 'var(--font-size-body)',
        control: 'var(--font-size-control)',
        callout: 'var(--font-size-callout)',
        caption: 'var(--font-size-caption)',
        code: 'var(--font-size-mono)',
      },
      spacing: {
        'ns-xxs': 'var(--space-xxs)',
        'ns-xs': 'var(--space-xs)',
        'ns-sm': 'var(--space-sm)',
        'ns-md': 'var(--space-md)',
        'ns-lg': 'var(--space-lg)',
        'ns-xl': 'var(--space-xl)',
        'ns-xxl': 'var(--space-xxl)',
        'ns-xxxl': 'var(--space-xxxl)',
        'control-xs': 'var(--control-height-xs)',
        'control-sm': 'var(--control-height-sm)',
        'control-md': 'var(--control-height-md)',
        'control-lg': 'var(--control-height-lg)',
      },
      opacity: {
        disabled: 'var(--opacity-disabled)',
      },
      ringColor: {
        focus: 'var(--focus-ring)',
      },
      backgroundImage: {
        // Interaction overlays: composite over whatever fill the surface already has.
        'overlay-hover': 'linear-gradient(var(--interaction-hover), var(--interaction-hover))',
        'overlay-selected': 'linear-gradient(var(--interaction-selected), var(--interaction-selected))',
        'overlay-pressed': 'linear-gradient(var(--interaction-pressed), var(--interaction-pressed))',
      },
      transitionDuration: {
        DEFAULT: 'var(--duration-fast)',
      },
    },
  },
}

export default notionTailwindPreset
