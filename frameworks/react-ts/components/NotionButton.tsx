import * as React from 'react'
import { cn } from '../utils/cn'

/**
 * Variants shared with SwiftUI / WPF: `primary`, `quiet`, `ghost`, `link`
 * (icon-only buttons use `size="icon"`). `outline` is the historical name of
 * `quiet`; `secondary`, `danger` and `success` are web-only tinted buttons.
 */
export type NotionButtonVariant =
  | 'primary'
  | 'quiet'
  | 'secondary'
  | 'outline'
  | 'ghost'
  | 'link'
  | 'danger'
  | 'success'

/** `xs` 26 · `sm` 32 · `md` 36 · `lg` 40 — the `layout.controlHeight*` ladder. */
export type NotionButtonSize = 'xs' | 'sm' | 'md' | 'lg' | 'icon'

export interface NotionButtonProps
  extends React.ButtonHTMLAttributes<HTMLButtonElement> {
  variant?: NotionButtonVariant
  size?: NotionButtonSize
}

/** Hover / pressed never swap the fill: they composite `interaction.*` over it. */
const OVERLAY = 'hover:bg-overlay-hover active:bg-overlay-pressed'

const QUIET = `bg-bg text-text border border-border-subtle hover:border-border-strong ${OVERLAY}`

const VARIANT_CLASSES: Record<NotionButtonVariant, string> = {
  primary:
    'bg-brand text-brand-fg border border-transparent font-semibold hover:bg-brand-hover active:bg-brand-hover active:scale-[0.985]',
  quiet: QUIET,
  outline: QUIET,
  secondary: `bg-bg-subtle text-text border border-border-subtle hover:border-border-strong ${OVERLAY}`,
  ghost: `bg-transparent text-text-muted border border-transparent hover:text-text ${OVERLAY}`,
  link: 'h-auto border-0 bg-transparent p-0 font-normal text-link underline decoration-transparent underline-offset-2 hover:decoration-current active:opacity-70 cursor-pointer',
  danger: `bg-status-danger-bg text-status-danger-fg border border-status-danger-border ${OVERLAY}`,
  success: `bg-status-success-bg text-status-success-fg border border-status-success-border ${OVERLAY}`,
}

const SIZE_CLASSES: Record<NotionButtonSize, string> = {
  xs: 'h-control-xs px-2.5 text-callout rounded-sm gap-1.5',
  sm: 'h-control-sm px-3 text-control rounded-sm gap-1.5',
  md: 'h-control-md px-3.5 text-control rounded-sm gap-2',
  lg: 'h-control-lg px-5 text-control rounded-md gap-2',
  icon: 'size-control-md rounded-sm p-0',
}

export const NotionButton = React.forwardRef<
  HTMLButtonElement,
  NotionButtonProps
>(({ className, variant = 'primary', size = 'md', type = 'button', ...props }, ref) => (
  <button
    ref={ref}
    type={type}
    className={cn(
      'inline-flex cursor-default items-center justify-center whitespace-nowrap font-medium transition focus-visible:outline-none focus-visible:ring-[3px] focus-visible:ring-focus disabled:pointer-events-none disabled:opacity-disabled [&_svg]:size-4 [&_svg]:shrink-0',
      variant !== 'link' && SIZE_CLASSES[size],
      VARIANT_CLASSES[variant],
      className,
    )}
    {...props}
  />
))
NotionButton.displayName = 'NotionButton'
