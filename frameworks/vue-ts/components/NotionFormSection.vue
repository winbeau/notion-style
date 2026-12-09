<script setup lang="ts">
withDefaults(defineProps<{ title?: string }>(), { title: '' })
</script>

<template>
  <section class="ns-formsection">
    <div v-if="title" class="ns-formsection-head">
      <b>{{ title }}</b>
      <hr class="ns-divider" />
    </div>
    <slot />
  </section>
</template>
