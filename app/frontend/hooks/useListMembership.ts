import { useForm, usePage } from '@inertiajs/react'
import { useState } from 'react'

import { listSlug } from '~/lib/studio'
import type { ListSummary } from '~/types/positionList'

export function useListMembership(listId: string | null) {
  const form = useForm({ position_ids: [] as string[] })
  const { noConfirmationNeeded, lists } = usePage<{ noConfirmationNeeded: boolean; lists: ListSummary[] }>().props
  const [pending, setPending] = useState<{ positionId: string; number: number; listId: string; name: string } | null>(null)

  function setMembership(positionId: string, add: boolean, number: number) {
    if (!listId || form.processing) return
    const list = lists.find((item) => item.id === listId)
    if (!add && !noConfirmationNeeded && list) {
      setPending({ positionId, number, listId, name: list.name })
      return
    }
    if (!add && !noConfirmationNeeded) return
    updateMembership(listId, number, add)
  }

  function updateMembership(targetId: string, number: number, add: boolean) {
    if (form.processing) return
    const url = `/lists/${listSlug(lists, targetId)}/positions/${number}`
    const options = { preserveScroll: true, onSuccess: () => setPending(null) }
    form.transform(() => ({}))
    if (add) form.put(url, options)
    else form.delete(url, options)
  }

  function addSelected(positionIds: string[], onSuccess: () => void) {
    if (!listId || form.processing || !positionIds.length) return

    form.transform(() => ({ position_ids: positionIds }))
    form.post(`/lists/${listSlug(lists, listId)}/positions/batch`, { preserveScroll: true, onSuccess })
  }

  return {
    setMembership, addSelected, processing: form.processing, pending,
    cancelRemoval: () => setPending(null),
    confirmRemoval: () => { if (pending) updateMembership(pending.listId, pending.number, false) },
  }
}
