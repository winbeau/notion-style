<script setup lang="ts">
import type { CategoryId } from '../../../core/generated/tokens'

withDefaults(defineProps<{ name: string; category?: CategoryId; size?: number }>(), {
  category: 'tools',
  size: 32,
})
</script>

<template>
  <span class="ns-avatar" role="img" :aria-label="name" :data-cat="category" :style="{ '--ns-size': `${size}px` }">
    {{ name.trim().slice(0, 1).toUpperCase() }}
  </span>
</template>
