<script setup lang="ts">
import type { StatusId } from '../../../core/generated/tokens'

withDefaults(defineProps<{ message: string; status?: StatusId }>(), { status: 'success' })
</script>

<template>
  <div class="ns-toast" role="status" aria-live="polite" :data-status="status">
    <span class="ns-dot" aria-hidden="true" />{{ message }}
  </div>
</template>
