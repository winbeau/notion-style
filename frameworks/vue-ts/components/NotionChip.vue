<script setup lang="ts">
const model = defineModel<boolean>({ default: false })
withDefaults(defineProps<{ label?: string; disabled?: boolean }>(), { label: '', disabled: false })
</script>

<template>
  <button
    type="button"
    class="ns-chip ns-ov"
    :class="{ 'is-selected': model, 'is-disabled': disabled }"
    :aria-pressed="model"
    :disabled="disabled"
    @click="model = !model"
  >
    <slot name="leading" />
    <slot>{{ label }}</slot>
  </button>
</template>
