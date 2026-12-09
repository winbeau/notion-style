<script setup lang="ts">
import type { CategoryId, StatusId } from '../../../core/generated/tokens'

defineProps<{
  items: ReadonlyArray<{
    label: string
    value: string | number
    detail?: string
    category?: CategoryId
    status?: StatusId
  }>
}>()
</script>

<template>
  <div class="ns-stats">
    <div v-for="item in items" :key="item.label" class="ns-stat" :data-cat="item.category" :data-status="item.status">
      <span class="ns-stat-label">
        <span v-if="item.category || item.status" class="ns-dot" aria-hidden="true" />{{ item.label }}
      </span>
      <span class="ns-stat-value">{{ item.value }}</span>
      <span v-if="item.detail" class="ns-stat-detail">{{ item.detail }}</span>
    </div>
  </div>
</template>
