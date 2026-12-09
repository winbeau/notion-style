<script setup lang="ts">
import { computed } from 'vue'
import NotionIcon from './NotionIcon.vue'
import type { NotionIconName } from './icons'

type Tone = 'neutral' | 'info' | 'success' | 'warning' | 'danger'
const props = withDefaults(defineProps<{ tone?: Tone; title?: string }>(), { tone: 'neutral', title: '' })

const ICONS: Record<Tone, NotionIconName> = {
  neutral: 'quote',
  info: 'info',
  success: 'checkCircle',
  warning: 'alertTriangle',
  danger: 'alertCircle',
}
const icon = computed(() => ICONS[props.tone])
</script>

<template>
  <div class="ns-callout" :data-status="tone" :role="tone === 'danger' ? 'alert' : 'note'">
    <NotionIcon :name="icon" />
    <div>
      <b v-if="title">{{ title }}</b>
      <span v-if="$slots.default"><slot /></span>
    </div>
  </div>
</template>
