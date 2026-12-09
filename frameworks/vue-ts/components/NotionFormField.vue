<script setup lang="ts">
withDefaults(defineProps<{ label: string; required?: boolean; for?: string }>(), {
  required: false,
  for: undefined,
})
</script>

<template>
  <div class="ns-formfield">
    <label :for="$props.for">
      {{ label }}<span v-if="required" class="ns-req" aria-label="必填">*</span>
    </label>
    <slot />
  </div>
</template>
