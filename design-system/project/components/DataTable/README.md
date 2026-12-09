# DataTable

数据库表格视图：表头与每一行共用同一组列定义。

| 框架 | 实现 |
|---|---|
| React | `NotionDataTable(columns, rows, rowKey, onSelect)`，列的 `cell(row)` 渲染单元格 |
| Vue | `NotionDataTable.vue`（`columns`，`rows`，`row-key`，`selectable`，插槽 `cell-<id>`） |
| Swift | `NotionDataTable(columns:rows:onSelect:row:)` · `NotionTableColumn`（`.fixed` / `.flexible(min:)`）· `NotionTableRowLayout` |
| WPF | 无 |

- 列宽只定义一次：表头和各行都从同一组列定义取 x 位置，禁止逐格手写宽度。Web 端对应同一个 `--ns-cols` 网格模板。
- 表头高 32、`surface.bgSubtle`、中等字重 `text.muted`，可带 `text.faint` 小图标。
- 行内边距 12 × 9，行间 1px `border.subtle`；整行悬停与按下叠 `interaction.*`，圆角为 0。
- 外框 1px `border.subtle`、圆角 `radii.md`。
- 行尾的次要操作悬停才出现。
- 日期、数量、ID 用等宽字体。空表默认文案「暂无数据」。
- 调用方提供：列定义、行数据、每行各列的单元格，可选的选中回调。
