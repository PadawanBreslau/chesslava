import { router, usePage } from '@inertiajs/react'

import { useTranslation } from '~/lib/i18n'
import type { ListSummary } from '~/types/positionList'

export default function ListSelector({ label, listId, urlFor, disabled, allowEmpty }: {
  label: string
  listId: string
  urlFor: (id: string) => string
  disabled?: boolean
  allowEmpty?: boolean
}) {
  const { lists } = usePage<{ lists: ListSummary[] }>().props
  const { t } = useTranslation()

  return (
    <label className="flex min-w-0 items-center gap-2 rounded-full border border-studio-border bg-studio-panel px-3 py-1 text-xs text-studio-muted">
      <span className="shrink-0">{label}:</span>
      <select
        value={listId}
        onChange={(event) => router.get(urlFor(event.target.value))}
        disabled={disabled}
        className="min-w-0 border-0 bg-transparent py-0 pr-7 pl-0 text-sm font-semibold text-studio-ink focus:ring-studio-primary"
      >
        {allowEmpty && <option value="">{t('uiNoTargetList')}</option>}
        {lists.map((list) => <option key={list.id} value={list.id}>{list.name}</option>)}
      </select>
    </label>
  )
}
