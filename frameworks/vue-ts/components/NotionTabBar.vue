<script setup lang="ts">
const model = defineModel<string>({ required: true })
const props = defineProps<{
  items: ReadonlyArray<{ id: string; label: string; count?: number | string }>
  ariaLabel?: string
}>()

function move(index: number, delta: number, event: KeyboardEvent) {
  const n = props.items.length
  if (n === 0) return
  const next = (index + delta + n) % n
  const item = props.items[next]
  if (!item) return
  model.value = item.id
  const tabs = (event.currentTarget as HTMLElement).parentElement?.querySelectorAll<HTMLElement>('[role="tab"]')
  tabs?.[next]?.focus()
}
</script>

<template>
  <div class="ns-tabs" role="tablist" :aria-label="ariaLabel">
    <button
      v-for="(item, index) in items"
      :key="item.id"
      type="button"
      role="tab"
      class="ns-tab ns-ov"
      :aria-selected="item.id === model"
      :tabindex="item.id === model ? 0 : -1"
      @click="model = item.id"
      @keydown.right="move(index, 1, $event)"
      @keydown.left="move(index, -1, $event)"
    >
      {{ item.label }}
      <i v-if="item.count != null">{{ item.count }}</i>
    </button>
  </div>
</template>
