export const secondaryButton = 'rounded-full border border-studio-border bg-white px-4 py-2 text-sm font-semibold text-studio-primary hover:bg-studio-accent disabled:opacity-60'
export const primaryButton = 'rounded-full border border-studio-primary bg-studio-primary px-4 py-2 text-sm font-semibold text-white hover:bg-studio-ink disabled:opacity-60'

export function studioUrl(path: string, page = 1, targetListId?: string | null) {
  const query = new URLSearchParams()
  if (page > 1) query.set('page', String(page))
  if (targetListId != null) query.set('target_list', targetListId)
  return query.size ? `${path}?${query}` : path
}

export function positionCount(count: number) {
  return `${count.toLocaleString()} ${count === 1 ? 'position' : 'positions'}`
}
