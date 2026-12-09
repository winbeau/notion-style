<script setup lang="ts">
import { computed } from 'vue'
import NotionIcon from './NotionIcon.vue'

// Menu picker: a transparent native <select> sits over the trigger, so keyboard,
// screen readers and mobile pickers all work.
const model = defineModel<string>({ default: '' })
const props = withDefaults(
  defineProps<{
    options: ReadonlyArray<{ value: string; label: string }>
    variant?: 'field' | 'chip' | 'ghost'
    placeholder?: string
    disabled?: boolean
    ariaLabel?: string
  }>(),
  { variant: 'field', placeholder: '请选择', disabled: false, ariaLabel: undefined },
)
const current = computed(() => props.options.find((o) => o.value === model.value))
</script>

<template>
  <span
    class="ns-menu"
    :class="{
      'ns-menu--field': variant === 'field',
      'ns-menu--chip': variant === 'chip',
      'ns-ov': variant !== 'field',
      'is-selected': variant === 'chip' && !!current,
      'is-disabled': disabled,
    }"
  >
    <span>{{ current ? current.label : placeholder }}</span>
    <NotionIcon name="chevronDown" />
    <select v-model="model" :disabled="disabled" :aria-label="ariaLabel">
      <option v-if="!current" value="" disabled>{{ placeholder }}</option>
      <option v-for="o in options" :key="o.value" :value="o.value">{{ o.label }}</option>
    </select>
  </span>
</template>
