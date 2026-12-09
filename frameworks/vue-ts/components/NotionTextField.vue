<script setup lang="ts">
import NotionIcon from './NotionIcon.vue'

const model = defineModel<string>({ default: '' })
withDefaults(
  defineProps<{
    placeholder?: string
    size?: 'xs' | 'sm' | 'md'
    surface?: 'subtle' | 'raised'
    monospaced?: boolean
    clearable?: boolean
    disabled?: boolean
    type?: string
  }>(),
  { placeholder: '', size: 'sm', surface: 'subtle', monospaced: false, clearable: false, disabled: false, type: 'text' },
)
</script>

<template>
  <div
    class="ns-field"
    :class="{
      'ns-field--sm': size === 'xs',
      'ns-field--lg': size === 'md',
      'ns-field--raised': surface === 'raised',
      'ns-field--mono': monospaced,
      'is-disabled': disabled,
    }"
  >
    <slot name="leading" />
    <input v-model="model" :type="type" :placeholder="placeholder" :disabled="disabled" />
    <button v-if="clearable && model" type="button" class="ns-field-clear" aria-label="清除" @click="model = ''">
      <NotionIcon name="x" />
    </button>
  </div>
</template>
