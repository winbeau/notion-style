<script setup lang="ts">
withDefaults(defineProps<{ title: string; count?: string | number }>(), { count: undefined })
</script>

<template>
  <div class="ns-sechead">
    <h3>{{ title }}</h3>
    <i v-if="count != null">{{ count }}</i>
    <div v-if="$slots.default"><slot /></div>
  </div>
</template>
