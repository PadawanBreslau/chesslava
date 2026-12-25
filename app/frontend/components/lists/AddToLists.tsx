import { useForm, usePage } from '@inertiajs/react'
import { useEffect, useId, useRef, useState } from 'react'

import { useTranslation } from '~/lib/i18n'
import { primaryButton, secondaryButton } from '~/lib/studio'
import type { Position } from '~/types/position'
import type { ListSummary } from '~/types/positionList'

export default function AddToLists({ position, compact = false }: { position: Position; compact?: boolean }) {
  const { t } = useTranslation()
  const title = t('uiAddPositionToLists', { number: position.ordinal_number })
  const { lists } = usePage<{ lists: ListSummary[] }>().props
  const form = useForm({ list_ids: [] as string[] })
  const [open, setOpen] = useState(false)
  const dialog = useRef<HTMLDialogElement>(null)
  const titleId = useId()

  useEffect(() => {
    if (open && dialog.current && !dialog.current.open) dialog.current.showModal()
  }, [open])

  function openPicker() {
    form.reset()
    setOpen(true)
  }

  return (
    <>
      <button
        type="button"
        className={compact ? secondaryButton : primaryButton}
        aria-label={compact ? title : undefined}
        aria-haspopup="dialog"
        onClick={openPicker}
      >
        {compact ? `＋ ${t('uiAdd')}` : t('uiAddToLists')}
      </button>
      <dialog
        ref={dialog}
        aria-labelledby={titleId}
        onClose={() => setOpen(false)}
        onCancel={(event) => { if (form.processing) event.preventDefault() }}
        className="m-auto w-[calc(100%-2rem)] max-w-md rounded-xl border border-studio-border bg-white p-6 text-studio-ink backdrop:bg-studio-ink/40"
      >
        <form className="space-y-4" onSubmit={(event) => {
          event.preventDefault()
          if (!form.data.list_ids.length || form.processing) return

          form.post(`/positions/${position.ordinal_number}/lists`, {
            preserveScroll: true,
            onSuccess: () => dialog.current?.close(),
          })
        }}>
          <h2 id={titleId} className="text-xl font-bold">{title}</h2>
          <fieldset disabled={form.processing} className="max-h-60 space-y-2 overflow-y-auto">
            <legend className="mb-2 text-sm text-studio-muted">{t('uiChooseLists')}</legend>
            {open && lists.map((list) => (
              <label key={list.id} className="flex items-center gap-2 rounded-lg border border-studio-border px-3 py-2 text-sm">
                <input
                  type="checkbox"
                  className="rounded border-studio-border text-studio-primary focus:ring-studio-primary"
                  checked={form.data.list_ids.includes(list.id)}
                  onChange={(event) => form.setData('list_ids', event.target.checked
                    ? [...form.data.list_ids, list.id]
                    : form.data.list_ids.filter((id) => id !== list.id))}
                />
                <span className="min-w-0 wrap-anywhere">{list.name}</span>
              </label>
            ))}
          </fieldset>
          <footer className="flex flex-wrap justify-end gap-2">
            <button type="button" className={secondaryButton} disabled={form.processing} onClick={() => dialog.current?.close()}>{t('uiCancel')}</button>
            <button type="submit" className={primaryButton} disabled={form.processing || !form.data.list_ids.length}>{t('uiAddToSelectedLists')}</button>
          </footer>
        </form>
      </dialog>
    </>
  )
}
