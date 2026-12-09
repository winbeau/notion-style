<script setup lang="ts" generic="Row extends Record<string, unknown>">
import { computed } from 'vue'

// The header and every row share one grid template (--ns-cols), so cells cannot
// drift out of their columns. Cell content comes from the `cell-<id>` slots.
const props = withDefaults(
  defineProps<{
    columns: ReadonlyArray<{ id: string; title: string; width?: string; align?: 'left' | 'center' | 'right' }>
    rows: ReadonlyArray<Row>
    rowKey: (row: Row) => string
    selectable?: boolean
    emptyTitle?: string
  }>(),
  { selectable: false, emptyTitle: '暂无数据' },
)
const emit = defineEmits<{ select: [row: Row] }>()

const template = computed(() => props.columns.map((c) => c.width ?? 'minmax(0, 1fr)').join(' '))
const alignClass = (align?: 'left' | 'center' | 'right') =>
  align === 'center' ? 'ns-al-c' : align === 'right' ? 'ns-al-r' : undefined
</script>

<template>
  <div class="ns-table" role="table" :style="{ '--ns-cols': template }">
    <div class="ns-table-head" role="row">
      <span v-for="c in columns" :key="c.id" class="ns-th" :class="alignClass(c.align)" role="columnheader">
        {{ c.title }}
      </span>
    </div>
    <div v-if="rows.length === 0" class="ns-table-empty">{{ emptyTitle }}</div>
    <component
      :is="selectable ? 'button' : 'div'"
      v-for="row in rows"
      v-else
      :key="rowKey(row)"
      :type="selectable ? 'button' : undefined"
      class="ns-table-row"
      :class="{ 'ns-ov': selectable }"
      role="row"
      @click="selectable && emit('select', row)"
    >
      <span v-for="c in columns" :key="c.id" :class="alignClass(c.align)" role="cell">
        <slot :name="`cell-${c.id}`" :row="row">{{ row[c.id] }}</slot>
      </span>
    </component>
  </div>
</template>
