<script setup lang="ts">
withDefaults(
  defineProps<{
    interactive?: boolean
    subtle?: boolean
    compact?: boolean
  }>(),
  {
    interactive: false,
    subtle: false,
    compact: false,
  },
)
</script>

<template>
  <article
    class="notion-card"
    :class="{
      'notion-card--interactive': interactive,
      'notion-card--subtle': subtle,
      'notion-card--compact': compact,
    }"
    :tabindex="interactive ? 0 : undefined"
  >
    <div v-if="$slots.meta" class="notion-card__meta">
      <slot name="meta" />
    </div>
    <h3 v-if="$slots.title" class="notion-card__title">
      <slot name="title" />
    </h3>
    <div class="notion-card__body">
      <slot />
    </div>
    <footer v-if="$slots.footer" class="notion-card__footer">
      <slot name="footer" />
    </footer>
  </article>
</template>

<style scoped>
.notion-card {
  display: flex;
  flex-direction: column;
  padding: 16px;
  border: 1px solid var(--color-border);
  border-radius: var(--radius-md);
  background: var(--color-bg);
  color: var(--color-text);
  box-shadow: var(--shadow-card);
  transition: box-shadow var(--transition);
}

.notion-card--subtle {
  background: var(--color-bg-subtle);
}

.notion-card--compact {
  padding: 12px 14px;
}

/* PARADIGM §3.4: hover only composites the overlay; border, fill and cursor stay. */
.notion-card--interactive:hover {
  background-image: linear-gradient(var(--interaction-hover), var(--interaction-hover));
}

.notion-card--interactive:active {
  background-image: linear-gradient(var(--interaction-pressed), var(--interaction-pressed));
}

.notion-card--interactive:focus-visible {
  outline: 0;
  box-shadow: var(--shadow-card), 0 0 0 3px var(--focus-ring);
}

.notion-card__meta {
  display: flex;
  align-items: center;
  gap: 8px;
  margin-bottom: 8px;
  font-size: 12px;
  color: var(--color-text-faint);
}

.notion-card__title {
  margin: 0 0 6px;
  font-family: var(--font-serif);
  font-size: var(--font-size-headline);
  font-weight: 600;
  line-height: 1.35;
  color: var(--color-text);
}

.notion-card__body {
  font-size: 14px;
  line-height: 1.6;
  color: var(--color-text-muted);
}

.notion-card__footer {
  display: flex;
  align-items: center;
  justify-content: space-between;
  margin-top: auto;
  padding-top: 12px;
  font-size: 12px;
  color: var(--color-text-faint);
}
</style>
