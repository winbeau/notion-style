<script setup lang="ts">
import NotionIcon from './NotionIcon.vue'

// Three-state triad (PARADIGM §3.1): skeleton → error → empty → content.
withDefaults(
  defineProps<{
    loading?: boolean
    error?: string | null
    empty?: boolean
    skeletonPreset?: 'list' | 'card' | 'paragraph'
    skeletonCount?: number
    emptyTitle?: string
    emptyDescription?: string
    emptyActionLabel?: string
    errorTitle?: string
    retryLabel?: string
  }>(),
  {
    loading: false,
    error: null,
    empty: false,
    skeletonPreset: 'list',
    skeletonCount: 3,
    emptyTitle: '暂无内容',
    emptyDescription: '',
    emptyActionLabel: '',
    errorTitle: '加载失败',
    retryLabel: '重试',
  },
)

const emit = defineEmits<{
  retry: []
  create: []
}>()
</script>

<template>
  <div v-if="loading" class="ns-skel" role="status" aria-live="polite" aria-label="加载中">
    <template v-for="n in skeletonCount" :key="n">
      <div v-if="skeletonPreset === 'card'" class="ns-skel-card">
        <span class="ns-bone" style="height: 88px; border-radius: var(--radius-sm)" />
        <span class="ns-bone" style="width: 75%; height: 13px" />
        <span class="ns-bone" style="width: 50%; height: 11px" />
      </div>
      <div v-else-if="skeletonPreset === 'paragraph'" class="ns-skel-para">
        <span class="ns-bone" style="width: 92%; height: 12px" />
        <span class="ns-bone" style="width: 84%; height: 12px" />
        <span class="ns-bone" style="width: 66%; height: 12px" />
      </div>
      <div v-else class="ns-skel-row">
        <span class="ns-bone" style="width: 32px; height: 32px; border-radius: var(--radius-sm)" />
        <div class="ns-skel-lines" style="flex: 1">
          <span class="ns-bone" style="width: 50%; height: 12px" />
          <span class="ns-bone" style="width: 34%; height: 10px" />
        </div>
      </div>
    </template>
  </div>

  <div v-else-if="error" class="ns-error" role="alert">
    <NotionIcon name="alertCircle" />
    <p class="ns-state-title">{{ errorTitle }}</p>
    <p class="ns-state-msg">{{ error }}</p>
    <button type="button" class="ns-btn ns-btn--quiet ns-ov ns-state-action" @click="emit('retry')">
      {{ retryLabel }}
    </button>
  </div>

  <div v-else-if="empty" class="ns-empty ns-empty--boxed" role="status" aria-live="polite">
    <NotionIcon name="inbox" />
    <p class="ns-state-title">{{ emptyTitle }}</p>
    <p v-if="emptyDescription" class="ns-state-msg">{{ emptyDescription }}</p>
    <slot name="empty-action">
      <button
        v-if="emptyActionLabel"
        type="button"
        class="ns-btn ns-btn--primary ns-state-action"
        @click="emit('create')"
      >
        {{ emptyActionLabel }}
      </button>
    </slot>
  </div>

  <slot v-else />
</template>
