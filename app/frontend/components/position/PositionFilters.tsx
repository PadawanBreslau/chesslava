import { useState } from 'react'

import type { PositionCatalog } from '~/hooks/usePositionCatalog'
import { useTranslation } from '~/lib/i18n'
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
  const { t, taxonomy } = useTranslation()
  const { id, slug, subcategories } = category
  const name = taxonomy('categories', slug, category.name)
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
          <button type="button" className="size-5 shrink-0" aria-label={t('positionFiltersToggleSubcategories', { name })} aria-expanded={expanded} onClick={() => setExpanded(!expanded)}>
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
          {taxonomy('subcategories', `${slug}/${subcategory.slug}`, subcategory.name)}
        </label>
      ))}
    </div>
  )
}

export function PositionFilters({ catalog, filters, apply }: FilterProps & { catalog: PositionCatalog }) {
  const { t, taxonomy } = useTranslation()
  const levels = [
    { id: null, name: t('positionFiltersAllLevels') },
    ...catalog.levels.map(({ id, name, slug }) => ({ id, name: taxonomy('levels', slug, name) })),
  ]

  return (
    <>
      <section className="space-y-2" aria-label={t('positionFiltersLevelHeading')}>
        <h2 className={heading}>{t('positionFiltersLevelHeading')}</h2>
        <div className="flex flex-wrap gap-1">
          {levels.map(({ id, name }) => (
            <button type="button" key={id ?? 'all'} aria-pressed={id === null ? filters.levelIds.length === 0 : filters.levelIds.includes(id)}
              className="rounded-full border border-studio-border bg-white px-2 py-1 text-xs font-semibold hover:bg-studio-accent aria-pressed:border-studio-primary aria-pressed:bg-studio-primary aria-pressed:text-white"
              onClick={() => apply({
                ...filters,
                levelIds: id === null
                  ? []
                  : filters.levelIds.includes(id)
                    ? without(filters.levelIds, id)
                    : [...filters.levelIds, id],
              })}
            >
              {name}
            </button>
          ))}
        </div>
      </section>
      <section className="space-y-2" aria-label={t('positionFiltersCategories')}>
        <div className="flex items-center justify-between gap-2">
          <h2 className={heading}>{t('positionFiltersCategories')}</h2>
          {hasFilters(filters) && <button type="button" className={textButton} onClick={() => apply(noFilters)}>{t('positionFiltersReset')}</button>}
        </div>
        {catalog.categories.map((category) => <CategoryFilter key={category.id} category={category} filters={filters} apply={apply} />)}
      </section>
    </>
  )
}

function activeChips(catalog: PositionCatalog | undefined, filters: LibraryFilters, { t, taxonomy }: Pick<ReturnType<typeof useTranslation>, 't' | 'taxonomy'>) {
  return [
    ...(catalog?.levels.filter(({ id }) => filters.levelIds.includes(id)).map((level) => ({
      id: level.id,
      label: t('positionFiltersLevelChip', { name: taxonomy('levels', level.slug, level.name) }),
      key: 'levelIds' as const,
    })) ?? []),
    ...(catalog?.categories ?? []).flatMap((category) => {
      const categoryName = taxonomy('categories', category.slug, category.name)
      return [
        ...(filters.categoryIds.includes(category.id) ? [{ id: category.id, label: categoryName, key: 'categoryIds' as const }] : []),
        ...category.subcategories.filter(({ id }) => filters.subcategoryIds.includes(id)).map(({ id, name, slug }) => ({
          id,
          label: t('positionFiltersSubcategoryChip', { category: categoryName, name: taxonomy('subcategories', `${category.slug}/${slug}`, name) }),
          key: 'subcategoryIds' as const,
        })),
      ]
    }),
  ]
}

export function ActivePositionFilters({ catalog, filters, apply }: FilterProps & { catalog?: PositionCatalog }) {
  const { t, taxonomy } = useTranslation()
  const chips = activeChips(catalog, filters, { t, taxonomy })
  const active = hasFilters(filters)

  return (
    <section aria-label={t('positionFiltersActive')} className="flex flex-wrap items-center gap-2 rounded-xl border border-studio-border bg-studio-panel p-3 text-sm">
      <span className="font-semibold">{t('positionFiltersActiveHeading')}</span>
      {!active && <span className="text-studio-muted">{t('positionFiltersNone')}</span>}
      {active && chips.length === 0 && <span className="text-studio-muted">{t('positionFiltersApplied')}</span>}
      {chips.map(({ id, label, key }) => (
        <button type="button" key={`${key}:${id}`} aria-label={t('positionFiltersRemoveChip', { label })}
          className="rounded-full border border-studio-border bg-studio-accent px-2 py-1 hover:bg-white"
          onClick={() => apply({ ...filters, [key]: without(filters[key], id) })}
        >
          {label} <span aria-hidden="true">×</span>
        </button>
      ))}
      {active && <button type="button" className={textButton} onClick={() => apply(noFilters)}>{t('positionFiltersClearAll')}</button>}
    </section>
  )
}
