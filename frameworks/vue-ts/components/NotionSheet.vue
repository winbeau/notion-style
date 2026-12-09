<script setup lang="ts">
defineProps<{ title: string }>()
</script>

<template>
  <div class="ns-sheet" role="dialog" :aria-label="title">
    <div class="ns-sheet-head"><h3>{{ title }}</h3></div>
    <div class="ns-sheet-body"><slot /></div>
    <div v-if="$slots.footer" class="ns-sheet-foot"><slot name="footer" /></div>
  </div>
</template>
