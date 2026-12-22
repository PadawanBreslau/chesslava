import { Head, Link, router, usePage } from '@inertiajs/react'
import { useState, type ReactNode } from 'react'

import { PositionsLayout } from '~/components/PositionsLayout'
import AddToLists from '~/components/lists/AddToLists'
import ListSelector from '~/components/lists/ListSelector'
import PositionCard, { positionGrid } from '~/components/position/PositionCard'
import { ActivePositionFilters, PositionFilters } from '~/components/position/PositionFilters'
import PositionPagination from '~/components/position/PositionPagination'
import { useListMembership } from '~/hooks/useListMembership'
import { usePositionCatalog } from '~/hooks/usePositionCatalog'
import { hasFilters, libraryUrl, noFilters, type LibraryFilters } from '~/lib/positionFilters'
import { positionCount, primaryButton, secondaryButton } from '~/lib/studio'
import type { PositionPage } from '~/types/position'
import type { ListSummary, MembershipProps } from '~/types/positionList'

type Props = PositionPage & MembershipProps & { page: number; filters: LibraryFilters }

function PositionsList({ page, positions, pagination, targetListId, memberIds, targetSelection, filters, filterChips }: Props & {
  targetSelection?: string
  filterChips: ReactNode
}) {
  const { signedIn } = usePage<{ signedIn: boolean }>().props
  const { setMembership, addSelected, processing } = useListMembership(targetListId)
  const [selectedIds, setSelectedIds] = useState<string[]>([])
  const pageUrl = (page: number) => libraryUrl(filters, page, targetSelection)

  function selectPosition(id: string, checked: boolean) {
    setSelectedIds((ids) => checked ? [...ids, id] : ids.filter((selected) => selected !== id))
  }

  return (
    <>
      <header className="sticky top-0 z-10 flex flex-wrap items-center justify-between gap-3 border-b border-studio-border bg-white px-6 py-3">
        <div className="flex min-w-0 flex-wrap items-center gap-3">
          {targetSelection !== undefined ? (
            <>
              <ListSelector label="Target list" listId={targetSelection} urlFor={(id) => libraryUrl(filters, page, id)} disabled={processing} allowEmpty />
              {targetListId && <Link href={`/lists/${targetListId}`} className={secondaryButton}>View list</Link>}
            </>
          ) : signedIn ? <p className="text-sm text-studio-muted">Create a list to save positions.</p> : (
            <p className="rounded-full border border-studio-border bg-studio-panel px-3 py-1 text-xs text-studio-muted">
              Viewing list: <strong className="text-studio-ink">All positions</strong>
            </p>
          )}
          <p className="font-mono text-xs text-studio-muted tabular-nums">{positionCount(pagination.count)}</p>
        </div>
        <PositionPagination pagination={pagination} urlFor={pageUrl} />
      </header>
      <main className="space-y-4 p-6">
        <h1 className="border-b border-studio-border pb-3 text-2xl font-bold tracking-tight">All positions</h1>
        {filterChips}
        {selectedIds.length > 0 && (
          <div className="flex flex-wrap items-center gap-3 rounded-xl border border-studio-border bg-studio-panel p-3">
            <span role="status" className="text-sm font-semibold">{selectedIds.length} selected</span>
            <button type="button" className={primaryButton} disabled={processing} onClick={() => addSelected(selectedIds, () => setSelectedIds([]))}>Add to list</button>
            <button type="button" className={secondaryButton} disabled={processing} onClick={() => setSelectedIds([])}>Clear</button>
          </div>
        )}
        {positions.length > 0 ? (
          <ul className={positionGrid}>
            {positions.map((position) => {
              const added = memberIds.includes(position.id)
              return (
                <PositionCard key={position.id} position={position} targetListId={targetSelection}>
                  {targetListId ? (
                    <div className="flex w-full flex-wrap items-center justify-between gap-2">
                      <input
                        type="checkbox"
                        aria-label={`Select position #${position.ordinal_number}`}
                        checked={selectedIds.includes(position.id)}
                        disabled={processing}
                        onChange={(event) => selectPosition(position.id, event.target.checked)}
                        className="rounded border-studio-border text-studio-primary focus:ring-studio-primary"
                      />
                      <button
                        type="button"
                        aria-label={`${added ? 'Remove' : 'Add'} position #${position.ordinal_number} ${added ? 'from' : 'to'} list`}
                        disabled={processing}
                        onClick={() => setMembership(position.id, !added)}
                        className={`${secondaryButton} ${added ? 'border-studio-primary bg-studio-accent' : ''}`}
                      >
                        {added ? '✓ Added' : '＋ Add'}
                      </button>
                    </div>
                  ) : targetSelection !== undefined && <AddToLists position={position} compact />}
                </PositionCard>
              )
            })}
          </ul>
        ) : (
          <div className="rounded-xl border border-studio-border bg-white p-8 text-center">
            <p role="status" className="text-sm text-studio-muted">{hasFilters(filters) && pagination.count === 0 ? 'No puzzles match these filters.' : 'No positions to display.'}</p>
            {hasFilters(filters) && pagination.count === 0 && (
              <Link href={libraryUrl(noFilters, 1, targetSelection)} className="text-sm font-semibold text-studio-primary underline">Clear all filters</Link>
            )}
            {page > 1 && <Link href={pageUrl(1)} className="text-sm font-semibold text-studio-primary underline">Go to first page</Link>}
          </div>
        )}
      </main>
    </>
  )
}

export default function Index(props: Props) {
  const { lists } = usePage<{ lists: ListSummary[] }>().props
  const targetSelection = lists.length ? props.targetListId ?? '' : undefined
  const { catalog, failed, retry } = usePositionCatalog()

  function apply(filters: LibraryFilters) {
    const url = libraryUrl(filters, 1, targetSelection)
    if (url !== libraryUrl(props.filters, props.page, targetSelection)) {
      router.get(url, {}, { preserveScroll: true, preserveState: true })
    }
  }

  const sidebar = catalog ? <PositionFilters catalog={catalog} filters={props.filters} apply={apply} /> : (
    <div role="status" className="text-sm text-studio-muted">
      {failed ? <>Could not load filters. <button type="button" className="font-semibold underline" onClick={retry}>Retry</button></> : 'Loading filters…'}
    </div>
  )

  return (
    <PositionsLayout targetListId={targetSelection} sidebarContent={sidebar}>
      <Head title="Positions" />
      <PositionsList key={libraryUrl(props.filters, props.page, targetSelection)} {...props} targetSelection={targetSelection}
        filterChips={<ActivePositionFilters catalog={catalog} filters={props.filters} apply={apply} />}
      />
    </PositionsLayout>
  )
}
