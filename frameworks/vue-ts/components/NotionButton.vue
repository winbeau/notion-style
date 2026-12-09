<script setup lang="ts">
// Variants shared with SwiftUI / WPF. Sizes follow layout.controlHeight*: xs 26 · sm 32 · md 36 · lg 40.
withDefaults(
  defineProps<{
    variant?: 'primary' | 'quiet' | 'ghost' | 'icon' | 'link'
    size?: 'xs' | 'sm' | 'md' | 'lg'
    danger?: boolean
    selected?: boolean
    disabled?: boolean
    type?: 'button' | 'submit' | 'reset'
  }>(),
  { variant: 'quiet', size: 'md', danger: false, selected: false, disabled: false, type: 'button' },
)
</script>

<template>
  <button v-if="variant === 'link'" :type="type" class="ns-link" :disabled="disabled">
    <slot />
  </button>
  <button
    v-else
    :type="type"
    class="ns-btn"
    :class="[
      `ns-btn--${variant}`,
      size === 'sm' ? '' : `ns-btn--${size}`,
      { 'ns-ov': variant !== 'primary', 'is-danger': danger, 'is-selected': selected },
    ]"
    :disabled="disabled"
  >
    <slot />
  </button>
</template>
