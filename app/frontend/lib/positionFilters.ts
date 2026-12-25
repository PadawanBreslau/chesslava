import { studioUrl } from '~/lib/studio'

export type LibraryFilters = {
  levelIds: string[]
  categoryIds: string[]
  subcategoryIds: string[]
}

export const noFilters: LibraryFilters = { levelIds: [], categoryIds: [], subcategoryIds: [] }

export function hasFilters({ levelIds, categoryIds, subcategoryIds }: LibraryFilters) {
  return Boolean(levelIds.length || categoryIds.length || subcategoryIds.length)
}

export function libraryUrl(filters: LibraryFilters, page = 1, targetListId?: string) {
  const query = new URLSearchParams()
  filters.levelIds.forEach((id) => query.append('level_ids[]', id))
  filters.categoryIds.forEach((id) => query.append('category_ids[]', id))
  filters.subcategoryIds.forEach((id) => query.append('subcategory_ids[]', id))
  return studioUrl('/positions', page, targetListId, query)
}
