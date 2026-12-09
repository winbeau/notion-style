<script setup lang="ts">
import { computed } from 'vue'
import type { CategoryId, StatusId } from '../../../core/generated/tokens'

const props = withDefaults(
  defineProps<{ value: number; category?: CategoryId; status?: StatusId; ariaLabel?: string }>(),
  { category: undefined, status: undefined, ariaLabel: undefined },
)
const clamped = computed(() => Math.min(1, Math.max(0, Number.isFinite(props.value) ? props.value : 0)))
const tinted = computed(() => Boolean(props.category || props.status))
</script>

<template>
  <div
    class="ns-progress"
    :class="{ 'ns-progress--tint': tinted, 'is-complete': clamped >= 1 && !tinted }"
    role="progressbar"
    :aria-label="ariaLabel"
    aria-valuemin="0"
    aria-valuemax="100"
    :aria-valuenow="Math.round(clamped * 100)"
    :data-cat="category"
    :data-status="status"
  >
    <i :style="{ width: `${clamped * 100}%` }" />
  </div>
</template>
