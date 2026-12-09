<script setup lang="ts">
const model = defineModel<boolean>({ default: false })
withDefaults(defineProps<{ label?: string; disabled?: boolean }>(), { label: '', disabled: false })
</script>

<template>
  <label class="ns-switch" :class="{ 'is-disabled': disabled }">
    <span><slot>{{ label }}</slot></span>
    <input v-model="model" type="checkbox" role="switch" :disabled="disabled" />
    <span class="ns-switch-track" aria-hidden="true" />
  </label>
</template>
