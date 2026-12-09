<script setup lang="ts">
withDefaults(defineProps<{ label: string; labelWidth?: number }>(), { labelWidth: undefined })
</script>

<template>
  <div class="ns-prop">
    <span class="ns-prop-label" :style="labelWidth != null ? { width: `${labelWidth}px` } : undefined">
      <slot name="icon" />{{ label }}
    </span>
    <div class="ns-prop-value"><slot /></div>
  </div>
</template>
