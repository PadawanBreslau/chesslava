import { useEffect, useId, useRef } from 'react'

import { useTranslation } from '~/lib/i18n'
import { primaryButton, secondaryButton } from '~/lib/studio'

export default function ConfirmationDialog({ open, title, description, processing, onCancel, onConfirm }: {
  open: boolean
  title: string
  description: string
  processing: boolean
  onCancel: () => void
  onConfirm: () => void
}) {
  const { t } = useTranslation()
  const dialog = useRef<HTMLDialogElement>(null)
  const titleId = useId()
  const descriptionId = useId()

  useEffect(() => {
    if (open && dialog.current && !dialog.current.open) dialog.current.showModal()
    if (!open && dialog.current?.open) dialog.current.close()
  }, [open])

  return (
    <dialog
      ref={dialog}
      aria-labelledby={titleId}
      aria-describedby={descriptionId}
      onClose={onCancel}
      onCancel={(event) => { if (processing) event.preventDefault() }}
      className="m-auto w-[calc(100%-2rem)] max-w-md rounded-2xl border border-studio-border bg-white p-6 text-studio-ink shadow-xl backdrop:bg-studio-ink/40"
    >
      <div className="space-y-5">
        <div className="flex items-start gap-4">
          <span aria-hidden="true" className="grid size-10 shrink-0 place-items-center rounded-full bg-studio-accent text-xl font-bold text-studio-primary">!</span>
          <div className="min-w-0 space-y-2">
            <h2 id={titleId} className="text-xl font-bold">{title}</h2>
            <p id={descriptionId} className="text-sm leading-6 text-studio-muted wrap-anywhere">{description}</p>
          </div>
        </div>
        <footer className="flex flex-wrap justify-end gap-2">
          <button type="button" className={secondaryButton} disabled={processing} autoFocus onClick={onCancel}>{t('uiCancel')}</button>
          <button type="button" className={primaryButton} disabled={processing} onClick={onConfirm}>{t('uiConfirm')}</button>
        </footer>
      </div>
    </dialog>
  )
}
