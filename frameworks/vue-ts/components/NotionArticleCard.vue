<script setup lang="ts">
import { getCategoryMeta, type CategoryId } from '../../../core/generated/tokens'
import NotionIcon from './NotionIcon.vue'

defineProps<{
  item: {
    id: string
    title: string
    summary: string
    category: CategoryId
    authorName: string
    readMinutes: number
    createdAtLabel: string
    likes: number
    comments: number
    liked?: boolean
  }
}>()
const emit = defineEmits<{ like: [id: string] }>()
</script>

<template>
  <article class="ns-article" :data-cat="item.category">
    <div class="ns-article-meta">
      <span class="ns-catpill">{{ getCategoryMeta(item.category).label }}</span>
      <span class="ns-article-time"><NotionIcon name="clock" /> {{ item.readMinutes }}m</span>
    </div>
    <h3>{{ item.title }}</h3>
    <p>{{ item.summary }}</p>
    <div class="ns-article-foot">
      <span class="ns-article-author">
        <span class="ns-article-initial">{{ item.authorName.slice(0, 1).toUpperCase() }}</span>
        <span>{{ item.authorName }}</span>
        <span aria-hidden="true">·</span>
        <span>{{ item.createdAtLabel }}</span>
      </span>
      <span class="ns-article-stats">
        <button
          type="button"
          class="ns-article-stat"
          :class="{ 'is-liked': item.liked }"
          :aria-pressed="Boolean(item.liked)"
          @click="emit('like', item.id)"
        >
          <NotionIcon name="heart" /> {{ item.likes }}
        </button>
        <span class="ns-article-stat"><NotionIcon name="message" /> {{ item.comments }}</span>
      </span>
    </div>
  </article>
</template>
