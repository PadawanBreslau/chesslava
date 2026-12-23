import { useForm, usePage } from '@inertiajs/react'

import { useTranslation } from '~/lib/i18n'

export function useListMembership(listId: string | null) {
  const form = useForm({ position_ids: [] as string[] })
  const { noConfirmationNeeded } = usePage<{ noConfirmationNeeded: boolean }>().props
  const { t } = useTranslation()

  function setMembership(positionId: string, add: boolean) {
    if (!listId || form.processing) return
    if (!add && !noConfirmationNeeded && !window.confirm(t('uiConfirmPositionRemoval'))) return

    const url = `/lists/${listId}/positions/${positionId}`
    const options = { preserveScroll: true }
    form.transform(() => ({}))
    if (add) form.put(url, options)
    else form.delete(url, options)
  }

  function addSelected(positionIds: string[], onSuccess: () => void) {
    if (!listId || form.processing || !positionIds.length) return

    form.transform(() => ({ position_ids: positionIds }))
    form.post(`/lists/${listId}/positions/batch`, { preserveScroll: true, onSuccess })
  }

  return { setMembership, addSelected, processing: form.processing }
}
