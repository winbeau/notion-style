// Input & navigation controls. Styles live in core/css/components-notion.css —
// import that stylesheet (plus core/generated/tokens.css) once in your app.
import * as React from 'react'
import { Check, ChevronDown, X, type LucideIcon } from 'lucide-react'
import { cn } from '../utils/cn'

export type NotionFieldSize = 'xs' | 'sm' | 'md'
export type NotionFieldSurface = 'subtle' | 'raised'

const FIELD_SIZE: Record<NotionFieldSize, string> = { xs: 'ns-field--sm', sm: '', md: 'ns-field--lg' }

export interface NotionTextFieldProps
  extends Omit<React.InputHTMLAttributes<HTMLInputElement>, 'value' | 'onChange' | 'size'> {
  value: string
  onChange: (value: string) => void
  size?: NotionFieldSize
  surface?: NotionFieldSurface
  monospaced?: boolean
  leadingIcon?: LucideIcon
  clearable?: boolean
}

/** Hairline text field with a 3px focus halo (SwiftUI `NotionTextField`). */
export const NotionTextField = React.forwardRef<HTMLInputElement, NotionTextFieldProps>(
  (
    {
      value,
      onChange,
      size = 'sm',
      surface = 'subtle',
      monospaced = false,
      leadingIcon: Icon,
      clearable = false,
      disabled,
      className,
      type = 'text',
      ...props
    },
    ref,
  ) => (
    <div
      className={cn(
        'ns-field',
        FIELD_SIZE[size],
        surface === 'raised' && 'ns-field--raised',
        monospaced && 'ns-field--mono',
        disabled && 'is-disabled',
        className,
      )}
    >
      {Icon ? <Icon className="ns-ico" aria-hidden /> : null}
      <input
        ref={ref}
        type={type}
        value={value}
        disabled={disabled}
        onChange={(e) => onChange(e.target.value)}
        {...props}
      />
      {clearable && value ? (
        <button type="button" className="ns-field-clear" aria-label="清除" onClick={() => onChange('')}>
          <X className="ns-ico" aria-hidden />
        </button>
      ) : null}
    </div>
  ),
)
NotionTextField.displayName = 'NotionTextField'

export interface NotionTextEditorProps
  extends React.TextareaHTMLAttributes<HTMLTextAreaElement> {
  surface?: NotionFieldSurface
}

/** Multi-line editor (SwiftUI `NotionTextEditor`). */
export const NotionTextEditor = React.forwardRef<HTMLTextAreaElement, NotionTextEditorProps>(
  ({ surface = 'subtle', className, ...props }, ref) => (
    <textarea
      ref={ref}
      className={cn('ns-editor', surface === 'raised' && 'ns-editor--raised', className)}
      {...props}
    />
  ),
)
NotionTextEditor.displayName = 'NotionTextEditor'

export interface NotionToggleProps {
  checked: boolean
  onCheckedChange: (checked: boolean) => void
  label?: React.ReactNode
  disabled?: boolean
  className?: string
}

/** 26×15 switch (SwiftUI `NotionSwitchToggleStyle`). */
export function NotionSwitch({ checked, onCheckedChange, label, disabled = false, className }: NotionToggleProps) {
  return (
    <label className={cn('ns-switch', disabled && 'is-disabled', className)}>
      <span>{label}</span>
      <input
        type="checkbox"
        role="switch"
        checked={checked}
        disabled={disabled}
        onChange={(e) => onCheckedChange(e.target.checked)}
      />
      <span className="ns-switch-track" aria-hidden />
    </label>
  )
}

/** 16×16 checkbox (SwiftUI `NotionCheckboxToggleStyle`). */
export function NotionCheckbox({ checked, onCheckedChange, label, disabled = false, className }: NotionToggleProps) {
  return (
    <label className={cn('ns-checkbox', disabled && 'is-disabled', className)}>
      <input
        type="checkbox"
        checked={checked}
        disabled={disabled}
        onChange={(e) => onCheckedChange(e.target.checked)}
      />
      <span className="ns-check" aria-hidden>
        <Check className="ns-ico" />
      </span>
      {label != null ? <span>{label}</span> : null}
    </label>
  )
}

export interface NotionSelectOption<T extends string = string> {
  value: T
  label: string
}

export interface NotionSelectProps<T extends string = string> {
  value: T | ''
  onValueChange: (value: T) => void
  options: ReadonlyArray<NotionSelectOption<T>>
  variant?: 'field' | 'chip' | 'ghost'
  placeholder?: string
  disabled?: boolean
  'aria-label'?: string
  className?: string
}

/**
 * Menu picker (SwiftUI `NotionMenuPicker`). A transparent native `<select>` sits
 * over the trigger, so keyboard, screen readers and mobile pickers all work.
 */
export function NotionSelect<T extends string = string>({
  value,
  onValueChange,
  options,
  variant = 'field',
  placeholder = '请选择',
  disabled = false,
  className,
  ...aria
}: NotionSelectProps<T>) {
  const current = options.find((o) => o.value === value)
  return (
    <span
      className={cn(
        'ns-menu',
        variant === 'field' && 'ns-menu--field',
        variant === 'chip' && 'ns-menu--chip',
        variant !== 'field' && 'ns-ov',
        variant === 'chip' && current && 'is-selected',
        disabled && 'is-disabled',
        className,
      )}
    >
      <span>{current ? current.label : placeholder}</span>
      <ChevronDown className="ns-ico" aria-hidden />
      <select
        value={value}
        disabled={disabled}
        aria-label={aria['aria-label']}
        onChange={(e) => onValueChange(e.target.value as T)}
      >
        {current ? null : (
          <option value="" disabled>
            {placeholder}
          </option>
        )}
        {options.map((o) => (
          <option key={o.value} value={o.value}>
            {o.label}
          </option>
        ))}
      </select>
    </span>
  )
}

export interface NotionChipProps
  extends Omit<React.ButtonHTMLAttributes<HTMLButtonElement>, 'children'> {
  label: string
  selected?: boolean
  leadingIcon?: LucideIcon
}

/** Boolean filter chip (SwiftUI `NotionChip`). */
export function NotionChip({ label, selected = false, leadingIcon: Icon, className, type = 'button', ...props }: NotionChipProps) {
  return (
    <button
      type={type}
      aria-pressed={selected}
      className={cn('ns-chip ns-ov', selected && 'is-selected', props.disabled && 'is-disabled', className)}
      {...props}
    >
      {Icon ? <Icon className="ns-ico" aria-hidden /> : null}
      {label}
    </button>
  )
}

export interface NotionTabItem<T extends string = string> {
  id: T
  label: string
  count?: number | string
}

/** Database-view tabs with an ink underline (SwiftUI `NotionTabBar`). */
export function NotionTabBar<T extends string = string>({
  items,
  value,
  onValueChange,
  className,
  'aria-label': ariaLabel,
}: {
  items: ReadonlyArray<NotionTabItem<T>>
  value: T
  onValueChange: (id: T) => void
  className?: string
  'aria-label'?: string
}) {
  const refs = React.useRef<Array<HTMLButtonElement | null>>([])
  const move = (from: number, delta: number) => {
    if (items.length === 0) return
    const next = (from + delta + items.length) % items.length
    const item = items[next]
    if (!item) return
    onValueChange(item.id)
    refs.current[next]?.focus()
  }
  return (
    <div role="tablist" aria-label={ariaLabel} className={cn('ns-tabs', className)}>
      {items.map((item, index) => {
        const selected = item.id === value
        return (
          <button
            key={item.id}
            ref={(el) => {
              refs.current[index] = el
            }}
            type="button"
            role="tab"
            aria-selected={selected}
            tabIndex={selected ? 0 : -1}
            className="ns-tab ns-ov"
            onClick={() => onValueChange(item.id)}
            onKeyDown={(e) => {
              if (e.key === 'ArrowRight') move(index, 1)
              else if (e.key === 'ArrowLeft') move(index, -1)
            }}
          >
            {item.label}
            {item.count != null ? <i>{item.count}</i> : null}
          </button>
        )
      })}
    </div>
  )
}

/** Label-above-control form row (SwiftUI `NotionFormField`). */
export function NotionFormField({
  label,
  required = false,
  htmlFor,
  className,
  children,
}: {
  label: string
  required?: boolean
  htmlFor?: string
  className?: string
  children: React.ReactNode
}) {
  return (
    <div className={cn('ns-formfield', className)}>
      <label htmlFor={htmlFor}>
        {label}
        {required ? (
          <span className="ns-req" aria-label="必填">
            *
          </span>
        ) : null}
      </label>
      {children}
    </div>
  )
}

/** Titled group of form rows (SwiftUI `NotionFormSection`). */
export function NotionFormSection({
  title,
  className,
  children,
}: {
  title?: string
  className?: string
  children: React.ReactNode
}) {
  return (
    <section className={cn('ns-formsection', className)}>
      {title ? (
        <div className="ns-formsection-head">
          <b>{title}</b>
          <hr className="ns-divider" />
        </div>
      ) : null}
      {children}
    </section>
  )
}

/** Sheet frame: serif title, scrolling body, action footer (SwiftUI `NotionSheetScaffold`). */
export function NotionSheetScaffold({
  title,
  footer,
  className,
  children,
}: {
  title: string
  footer?: React.ReactNode
  className?: string
  children: React.ReactNode
}) {
  return (
    <div role="dialog" aria-label={title} className={cn('ns-sheet', className)}>
      <div className="ns-sheet-head">
        <h3>{title}</h3>
      </div>
      <div className="ns-sheet-body">{children}</div>
      {footer ? <div className="ns-sheet-foot">{footer}</div> : null}
    </div>
  )
}
