// Data display & workspace components. Styles live in core/css/components-notion.css —
// import that stylesheet (plus core/generated/tokens.css) once in your app.
import * as React from 'react'
import {
  AlertCircle,
  AlertTriangle,
  CheckCircle2,
  Info,
  Quote,
  type LucideIcon,
} from 'lucide-react'
import type { CategoryId, StatusId } from '../../../core/generated/tokens'
import { cn } from '../utils/cn'

/** `data-cat` / `data-status` give an element its --ns-fg / --ns-text / --ns-tint / --ns-line. */
function semantic(category?: CategoryId, status?: StatusId): { 'data-cat'?: CategoryId; 'data-status'?: StatusId } {
  if (status) return { 'data-status': status }
  if (category) return { 'data-cat': category }
  return {}
}

/** Neutral / category / status tag (SwiftUI `NotionBadge`). */
export function NotionBadge({
  label,
  monospaced = false,
  category,
  status,
  showDot = false,
  className,
}: {
  label: string
  monospaced?: boolean
  category?: CategoryId
  status?: StatusId
  showDot?: boolean
  className?: string
}) {
  return (
    <span className={cn('ns-badge', monospaced && 'ns-badge--mono', className)} {...semantic(category, status)}>
      {showDot ? <span className="ns-dot" aria-hidden /> : null}
      {label}
    </span>
  )
}

/** Initial-letter avatar on a category tint (SwiftUI `NotionAvatar`). */
export function NotionAvatar({
  name,
  category = 'tools',
  size = 32,
  className,
}: {
  name: string
  category?: CategoryId
  size?: number
  className?: string
}) {
  return (
    <span
      role="img"
      aria-label={name}
      data-cat={category}
      className={cn('ns-avatar', className)}
      style={{ '--ns-size': `${size}px` } as React.CSSProperties}
    >
      {name.trim().slice(0, 1).toUpperCase()}
    </span>
  )
}

export type NotionCalloutTone = 'neutral' | 'info' | 'success' | 'warning' | 'danger'

const CALLOUT_ICON: Record<NotionCalloutTone, LucideIcon> = {
  neutral: Quote,
  info: Info,
  success: CheckCircle2,
  warning: AlertTriangle,
  danger: AlertCircle,
}

/** Tinted note block (SwiftUI `NotionCallout`). */
export function NotionCallout({
  tone = 'neutral',
  title,
  icon,
  className,
  children,
}: {
  tone?: NotionCalloutTone
  title?: string
  icon?: LucideIcon
  className?: string
  children?: React.ReactNode
}) {
  const Icon = icon ?? CALLOUT_ICON[tone]
  return (
    <div role={tone === 'danger' ? 'alert' : 'note'} data-status={tone} className={cn('ns-callout', className)}>
      <Icon className="ns-ico" aria-hidden />
      <div>
        {title ? <b>{title}</b> : null}
        {children != null ? <span>{children}</span> : null}
      </div>
    </div>
  )
}

/** Label / value line of a property list (SwiftUI `NotionPropertyRow`). */
export function NotionPropertyRow({
  label,
  icon: Icon,
  labelWidth,
  className,
  children,
}: {
  label: string
  icon?: LucideIcon
  labelWidth?: number
  className?: string
  children: React.ReactNode
}) {
  return (
    <div className={cn('ns-prop', className)}>
      <span className="ns-prop-label" style={labelWidth != null ? { width: labelWidth } : undefined}>
        {Icon ? <Icon className="ns-ico" aria-hidden /> : null}
        {label}
      </span>
      <div className="ns-prop-value">{children}</div>
    </div>
  )
}

export interface NotionStat {
  label: string
  value: React.ReactNode
  detail?: string
  category?: CategoryId
  status?: StatusId
}

/** Hairline-divided KPI strip (SwiftUI `NotionStatStrip`). */
export function NotionStatStrip({ items, className }: { items: ReadonlyArray<NotionStat>; className?: string }) {
  return (
    <div className={cn('ns-stats', className)}>
      {items.map((item) => (
        <div key={item.label} className="ns-stat" {...semantic(item.category, item.status)}>
          <span className="ns-stat-label">
            {item.category || item.status ? <span className="ns-dot" aria-hidden /> : null}
            {item.label}
          </span>
          <span className="ns-stat-value">{item.value}</span>
          {item.detail ? <span className="ns-stat-detail">{item.detail}</span> : null}
        </div>
      ))}
    </div>
  )
}

/** 4px progress bar; turns `chart.secondary` when complete (SwiftUI `NotionProgressBar`). */
export function NotionProgressBar({
  value,
  category,
  status,
  className,
  'aria-label': ariaLabel,
}: {
  value: number
  category?: CategoryId
  status?: StatusId
  className?: string
  'aria-label'?: string
}) {
  const clamped = Math.min(1, Math.max(0, Number.isFinite(value) ? value : 0))
  const tinted = Boolean(category || status)
  return (
    <div
      role="progressbar"
      aria-label={ariaLabel}
      aria-valuemin={0}
      aria-valuemax={100}
      aria-valuenow={Math.round(clamped * 100)}
      className={cn('ns-progress', tinted && 'ns-progress--tint', clamped >= 1 && !tinted && 'is-complete', className)}
      {...semantic(category, status)}
    >
      <i style={{ width: `${clamped * 100}%` }} />
    </div>
  )
}

/** Elevated status message (SwiftUI `NotionToast`). */
export function NotionToast({
  message,
  status = 'success',
  className,
}: {
  message: string
  status?: StatusId
  className?: string
}) {
  return (
    <div role="status" aria-live="polite" data-status={status} className={cn('ns-toast', className)}>
      <span className="ns-dot" aria-hidden />
      {message}
    </div>
  )
}

/** Sidebar surface (`bgSubtle`) that holds `NotionSidebarRow`s. */
export function NotionSidebar({ className, ...props }: React.HTMLAttributes<HTMLElement>) {
  return <nav className={cn('ns-sidebar', className)} {...props} />
}

/** Sidebar navigation row (SwiftUI `NotionSidebarRow`). */
export function NotionSidebarRow({
  label,
  icon: Icon,
  badge,
  selected = false,
  disabled = false,
  onClick,
  className,
}: {
  label: string
  icon?: LucideIcon
  badge?: string | number
  selected?: boolean
  disabled?: boolean
  onClick?: () => void
  className?: string
}) {
  return (
    <button
      type="button"
      disabled={disabled}
      aria-current={selected ? 'page' : undefined}
      onClick={onClick}
      className={cn('ns-siderow ns-ov', selected && 'is-selected', disabled && 'is-disabled', className)}
    >
      {Icon ? <Icon className="ns-ico" aria-hidden /> : null}
      <span>{label}</span>
      {badge != null ? <span className="ns-sidebadge">{badge}</span> : null}
    </button>
  )
}

/** Serif section heading with a mono count and trailing actions (SwiftUI `NotionSectionHeader`). */
export function NotionSectionHeader({
  title,
  count,
  trailing,
  className,
}: {
  title: string
  count?: number | string
  trailing?: React.ReactNode
  className?: string
}) {
  return (
    <div className={cn('ns-sechead', className)}>
      <h3>{title}</h3>
      {count != null ? <i>{count}</i> : null}
      {trailing ? <div>{trailing}</div> : null}
    </div>
  )
}

export interface NotionTableColumn<Row> {
  id: string
  title: string
  /** CSS grid track, e.g. `120px` or `minmax(0, 2fr)`. Defaults to `minmax(0, 1fr)`. */
  width?: string
  align?: 'left' | 'center' | 'right'
  icon?: LucideIcon
  render: (row: Row) => React.ReactNode
}

const ALIGN_CLASS = { left: undefined, center: 'ns-al-c', right: 'ns-al-r' } as const

/**
 * Database "Table" view (SwiftUI `NotionDataTable`). The header and every row share
 * one grid template, so cells can never drift out of their columns.
 */
export function NotionDataTable<Row>({
  columns,
  rows,
  getRowKey,
  onSelect,
  emptyTitle = '暂无数据',
  className,
}: {
  columns: ReadonlyArray<NotionTableColumn<Row>>
  rows: ReadonlyArray<Row>
  getRowKey: (row: Row) => string
  onSelect?: (row: Row) => void
  emptyTitle?: string
  className?: string
}) {
  const template = columns.map((c) => c.width ?? 'minmax(0, 1fr)').join(' ')
  const cells = (row: Row) =>
    columns.map((c) => (
      <span key={c.id} role="cell" className={ALIGN_CLASS[c.align ?? 'left']}>
        {c.render(row)}
      </span>
    ))
  return (
    <div role="table" className={cn('ns-table', className)} style={{ '--ns-cols': template } as React.CSSProperties}>
      <div role="row" className="ns-table-head">
        {columns.map((c) => (
          <span key={c.id} role="columnheader" className={cn('ns-th', ALIGN_CLASS[c.align ?? 'left'])}>
            {c.icon ? <c.icon className="ns-ico" aria-hidden /> : null}
            {c.title}
          </span>
        ))}
      </div>
      {rows.length === 0 ? (
        <div className="ns-table-empty">{emptyTitle}</div>
      ) : (
        rows.map((row) =>
          onSelect ? (
            <button
              key={getRowKey(row)}
              type="button"
              role="row"
              className="ns-table-row ns-ov"
              onClick={() => onSelect(row)}
            >
              {cells(row)}
            </button>
          ) : (
            <div key={getRowKey(row)} role="row" className="ns-table-row">
              {cells(row)}
            </div>
          ),
        )
      )}
    </div>
  )
}
