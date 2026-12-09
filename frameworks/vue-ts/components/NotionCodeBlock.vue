<script setup lang="ts">
import { onBeforeUnmount, ref } from 'vue'
import NotionIcon from './NotionIcon.vue'

const props = withDefaults(defineProps<{ code: string; language?: string; title?: string }>(), {
  language: '',
  title: '',
})
const copied = ref(false)
let timer: ReturnType<typeof setTimeout> | undefined

async function copy() {
  try {
    await navigator.clipboard.writeText(props.code)
    copied.value = true
    clearTimeout(timer)
    timer = setTimeout(() => (copied.value = false), 2000)
  } catch {
    /* clipboard is unavailable outside a secure context */
  }
}
onBeforeUnmount(() => clearTimeout(timer))
</script>

<template>
  <div class="ns-code">
    <div class="ns-code-head">
      <div>
        <span v-if="language" class="ns-code-lang">{{ language }}</span>
        <span v-if="title" class="ns-code-title">{{ title }}</span>
      </div>
      <button
        type="button"
        class="ns-code-copy"
        :class="{ 'is-copied': copied }"
        :aria-label="copied ? '已复制代码' : '复制代码'"
        @click="copy"
      >
        <NotionIcon :name="copied ? 'check' : 'copy'" />{{ copied ? '已复制' : '复制' }}
      </button>
    </div>
    <pre><code><slot>{{ code }}</slot></code></pre>
  </div>
</template>
