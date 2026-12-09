<script setup lang="ts">
withDefaults(
  defineProps<{ label: string; badge?: string | number; selected?: boolean; disabled?: boolean }>(),
  { badge: undefined, selected: false, disabled: false },
)
</script>

<template>
  <button
    type="button"
    class="ns-siderow ns-ov"
    :class="{ 'is-selected': selected, 'is-disabled': disabled }"
    :aria-current="selected ? 'page' : undefined"
    :disabled="disabled"
  >
    <slot name="icon" />
    <span>{{ label }}</span>
    <span v-if="badge != null" class="ns-sidebadge">{{ badge }}</span>
  </button>
</template>
