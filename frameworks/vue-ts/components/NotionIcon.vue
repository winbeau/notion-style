<script setup lang="ts">
import { NOTION_ICONS, type NotionIconName } from './icons'

defineProps<{ name: NotionIconName }>()
</script>

<template>
  <svg class="ns-ico" viewBox="0 0 24 24" aria-hidden="true">
    <component :is="tag" v-for="([tag, attrs], i) in NOTION_ICONS[name]" :key="i" v-bind="attrs" />
  </svg>
</template>
