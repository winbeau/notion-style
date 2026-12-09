<script setup lang="ts">
import NotionIcon from './NotionIcon.vue'

const model = defineModel<boolean>({ default: false })
withDefaults(defineProps<{ label?: string; disabled?: boolean }>(), { label: '', disabled: false })
</script>

<template>
  <label class="ns-checkbox" :class="{ 'is-disabled': disabled }">
    <input v-model="model" type="checkbox" :disabled="disabled" />
    <span class="ns-check" aria-hidden="true"><NotionIcon name="check" /></span>
    <span><slot>{{ label }}</slot></span>
  </label>
</template>
