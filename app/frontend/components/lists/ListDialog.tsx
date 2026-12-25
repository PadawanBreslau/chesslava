import { useForm } from '@inertiajs/react'
import { useId, useRef } from 'react'

import { useTranslation } from '~/lib/i18n'
import { primaryButton, secondaryButton } from '~/lib/studio'
import type { PositionList } from '~/types/positionList'

export default function ListDialog({ list }: { list?: PositionList }) {
  const { t } = useTranslation()
  const dialog = useRef<HTMLDialogElement>(null)
  const titleId = useId()
  const initialValues = { name: list?.name ?? '', description: list?.description ?? '' }
  const form = useForm(initialValues)
  const options = { preserveScroll: true, onSuccess: () => dialog.current?.close() }

  function openDialog() {
    form.setData(initialValues)
    form.clearErrors()
    dialog.current?.showModal()
  }

  return (
    <>
      <button type="button" className={secondaryButton} onClick={openDialog}>
        {list ? t('uiEditList') : <><span aria-hidden="true">＋ </span>{t('uiNewList')}</>}
      </button>
      <dialog
        ref={dialog}
        aria-labelledby={titleId}
        onCancel={(event) => { if (form.processing) event.preventDefault() }}
        className="m-auto w-[calc(100%-2rem)] max-w-md rounded-xl border border-studio-border bg-white p-6 text-studio-ink backdrop:bg-studio-ink/40"
      >
        <form
          className="space-y-4"
          onSubmit={(event) => {
            event.preventDefault()
            if (list) form.patch(`/lists/${list.slug}`, options)
            else form.post('/lists', options)
          }}
        >
          <h2 id={titleId} className="text-xl font-bold">{list ? t('uiEditWorksheet') : t('uiCreateWorksheet')}</h2>
          <label className="block space-y-1 text-sm font-semibold">
            <span>{t('uiListName')}</span>
            <input
              required
              value={form.data.name}
              onChange={(event) => form.setData('name', event.target.value)}
              placeholder={t('uiListNameExample')}
              className="block w-full rounded-lg border-studio-border bg-studio-bg text-sm focus:border-studio-primary focus:ring-studio-primary"
            />
          </label>
          <label className="block space-y-1 text-sm font-semibold">
            <span>{t('uiDescription')} <span className="font-normal text-studio-muted">{t('uiOptional')}</span></span>
            <textarea
              rows={3}
              value={form.data.description}
              onChange={(event) => form.setData('description', event.target.value)}
              className="block w-full rounded-lg border-studio-border bg-studio-bg text-sm focus:border-studio-primary focus:ring-studio-primary"
            />
          </label>
          {form.hasErrors && (
            <ul role="alert" className="space-y-1 text-sm text-studio-primary">
              {Object.entries(form.errors).map(([field, messages]) => (
                <li key={field}>{Array.isArray(messages) ? messages.join(', ') : messages}</li>
              ))}
            </ul>
          )}
          <footer className="flex flex-wrap justify-end gap-2">
            <button type="button" className={secondaryButton} disabled={form.processing} onClick={() => dialog.current?.close()}>{t('uiCancel')}</button>
            <button type="submit" className={primaryButton} disabled={form.processing || !form.data.name.trim()}>
              {list ? t('uiSaveChanges') : t('uiCreateList')}
            </button>
          </footer>
        </form>
      </dialog>
    </>
  )
}
