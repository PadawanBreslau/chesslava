import { studioUrl } from '~/lib/studio'

export type LibraryFilters = {
  levelId: string | null
  categoryIds: string[]
  subcategoryIds: string[]
}

export const noFilters: LibraryFilters = { levelId: null, categoryIds: [], subcategoryIds: [] }

export function hasFilters({ levelId, categoryIds, subcategoryIds }: LibraryFilters) {
  return Boolean(levelId || categoryIds.length || subcategoryIds.length)
}

export function libraryUrl(filters: LibraryFilters, page = 1, targetListId?: string) {
  const query = new URLSearchParams()
  if (filters.levelId) query.set('level_id', filters.levelId)
  filters.categoryIds.forEach((id) => query.append('category_ids[]', id))
  filters.subcategoryIds.forEach((id) => query.append('subcategory_ids[]', id))
  return studioUrl('/positions', page, targetListId, query)
}
