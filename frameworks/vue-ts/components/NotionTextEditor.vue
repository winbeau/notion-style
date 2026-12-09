<script setup lang="ts">
const model = defineModel<string>({ default: '' })
withDefaults(
  defineProps<{ placeholder?: string; surface?: 'subtle' | 'raised'; rows?: number; disabled?: boolean }>(),
  { placeholder: '', surface: 'subtle', rows: 4, disabled: false },
)
</script>

<template>
  <textarea
    v-model="model"
    class="ns-editor"
    :class="{ 'ns-editor--raised': surface === 'raised' }"
    :placeholder="placeholder"
    :rows="rows"
    :disabled="disabled"
  />
</template>
