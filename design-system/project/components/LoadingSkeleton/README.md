# LoadingSkeleton

加载态：按目标布局选骨架预设。

| 框架 | 实现 |
|---|---|
| React | `LoadingSkeleton(preset, count)` · `SkeletonBar` |
| Vue | `StateTriad.vue` 的 `loading`，`skeleton-preset` |
| Swift | `NotionLoadingSkeleton(preset:count:accessibilityLabel:)` |
| WPF | `NotionSkeletonBarStyle`（按目标布局叠放） |

- 三个预设：`list` / `card` / `paragraph`。
- 骨架条用 `surface.bgHover`，圆角 `radii.xs`，不透明度在 1 与 0.45 之间往复。
- 带 `role="status"`、`aria-live="polite"`，无障碍标签「加载中」；系统开启「减弱动态效果」时停止脉动。
- 在目标内容所在的同一个容器里原位切换，不另起占位提示框。
- 调用方提供：预设与条数。
