import { useState } from 'react'

import type { PositionCatalog } from '~/hooks/usePositionCatalog'
import { hasFilters, noFilters, type LibraryFilters } from '~/lib/positionFilters'

type FilterProps = {
  filters: LibraryFilters
  apply: (filters: LibraryFilters) => void
}

const heading = 'text-xs font-medium tracking-wider text-studio-muted uppercase'
const textButton = 'text-sm font-semibold text-studio-primary hover:underline'
const checkbox = 'rounded border-studio-border text-studio-primary focus:ring-studio-primary'

function without(ids: string[], id: string) {
  return ids.filter((value) => value !== id)
}

function CategoryFilter({ category, filters, apply }: FilterProps & { category: PositionCatalog['categories'][number] }) {
  const { id, name, subcategories } = category
  const children = subcategories.map((subcategory) => subcategory.id)
  const wholeCategory = filters.categoryIds.includes(id)
  const selectedChildren = children.filter((child) => filters.subcategoryIds.includes(child))
  const allSelected = wholeCategory || (children.length > 0 && selectedChildren.length === children.length)
  const otherChildren = filters.subcategoryIds.filter((child) => !children.includes(child))
  const [expanded, setExpanded] = useState(selectedChildren.length > 0)

  function toggleCategory() {
    apply({ ...filters, categoryIds: allSelected ? without(filters.categoryIds, id) : [...filters.categoryIds, id], subcategoryIds: otherChildren })
  }

  function toggleChild(child: string) {
    const checked = wholeCategory || selectedChildren.includes(child)
    const checkedChildren = wholeCategory ? children : selectedChildren
    const next = checked ? without(checkedChildren, child) : [...checkedChildren, child]
    apply({ ...filters, categoryIds: without(filters.categoryIds, id), subcategoryIds: [...otherChildren, ...next] })
  }

  return (
    <div>
      <div className="flex items-center gap-2 rounded-lg px-1 py-1 hover:bg-studio-accent">
        {children.length > 0 && (
          <button type="button" className="size-5 shrink-0" aria-label={`Toggle ${name} subcategories`} aria-expanded={expanded} onClick={() => setExpanded(!expanded)}>
            <span aria-hidden="true">{expanded ? '▾' : '▸'}</span>
          </button>
        )}
        <label className="flex cursor-pointer items-center gap-2 text-sm">
          <input type="checkbox" className={checkbox} checked={allSelected} onChange={toggleCategory}
            ref={(input) => { if (input) input.indeterminate = !allSelected && selectedChildren.length > 0 }}
          />
          {name}
        </label>
      </div>
      {expanded && subcategories.map((subcategory) => (
        <label key={subcategory.id} className="ml-7 flex cursor-pointer items-center gap-2 rounded-lg px-1 py-1 text-sm hover:bg-studio-accent">
          <input type="checkbox" className={checkbox} checked={wholeCategory || selectedChildren.includes(subcategory.id)} onChange={() => toggleChild(subcategory.id)} />
          {subcategory.name}
        </label>
      ))}
    </div>
  )
}

export function PositionFilters({ catalog, filters, apply }: FilterProps & { catalog: PositionCatalog }) {
  return (
    <>
      <section className="space-y-2" aria-label="Level (Elo)">
        <h2 className={heading}>Level (Elo)</h2>
        <div className="flex flex-wrap gap-1">
          {[{ id: null, name: 'All levels' }, ...catalog.levels].map(({ id, name }) => (
            <button type="button" key={id ?? 'all'} aria-pressed={id === filters.levelId}
              className="rounded-full border border-studio-border bg-white px-2 py-1 text-xs font-semibold hover:bg-studio-accent aria-pressed:border-studio-primary aria-pressed:bg-studio-primary aria-pressed:text-white"
              onClick={() => apply({ ...filters, levelId: id })}
            >
              {name}
            </button>
          ))}
        </div>
      </section>
      <section className="space-y-2" aria-label="Categories">
        <div className="flex items-center justify-between gap-2">
          <h2 className={heading}>Categories</h2>
          {hasFilters(filters) && <button type="button" className={textButton} onClick={() => apply(noFilters)}>Reset</button>}
        </div>
        {catalog.categories.map((category) => <CategoryFilter key={category.id} category={category} filters={filters} apply={apply} />)}
      </section>
    </>
  )
}

function activeChips(catalog: PositionCatalog | undefined, filters: LibraryFilters) {
  const level = catalog?.levels.find((option) => option.id === filters.levelId)
  return [
    ...(level ? [{ id: level.id, label: `Level: ${level.name}`, key: 'levelId' as const }] : []),
    ...(catalog?.categories ?? []).flatMap((category) => [
      ...(filters.categoryIds.includes(category.id) ? [{ id: category.id, label: category.name, key: 'categoryIds' as const }] : []),
      ...category.subcategories.filter(({ id }) => filters.subcategoryIds.includes(id)).map(({ id, name }) => (
        { id, label: `${category.name} › ${name}`, key: 'subcategoryIds' as const }
      )),
    ]),
  ]
}

export function ActivePositionFilters({ catalog, filters, apply }: FilterProps & { catalog?: PositionCatalog }) {
  const chips = activeChips(catalog, filters)
  const active = hasFilters(filters)

  return (
    <section aria-label="Active filters" className="flex flex-wrap items-center gap-2 rounded-xl border border-studio-border bg-studio-panel p-3 text-sm">
      <span className="font-semibold">Active filters:</span>
      {!active && <span className="text-studio-muted">None — showing all positions</span>}
      {active && chips.length === 0 && <span className="text-studio-muted">Filters applied</span>}
      {chips.map(({ id, label, key }) => (
        <button type="button" key={`${key}:${id}`} aria-label={`Remove ${label} filter`}
          className="rounded-full border border-studio-border bg-studio-accent px-2 py-1 hover:bg-white"
          onClick={() => apply(key === 'levelId' ? { ...filters, levelId: null } : { ...filters, [key]: without(filters[key], id) })}
        >
          {label} <span aria-hidden="true">×</span>
        </button>
      ))}
      {active && <button type="button" className={textButton} onClick={() => apply(noFilters)}>Clear all</button>}
    </section>
  )
}
