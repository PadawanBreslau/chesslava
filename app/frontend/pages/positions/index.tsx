import { Head, Link, router, usePage } from '@inertiajs/react'
import { useState, type ReactNode } from 'react'

import { PositionsLayout } from '~/components/PositionsLayout'
import ConfirmationDialog from '~/components/ConfirmationDialog'
import AddToLists from '~/components/lists/AddToLists'
import ListSelector from '~/components/lists/ListSelector'
import PositionCard, { positionGrid, type PositionGridColumns } from '~/components/position/PositionCard'
import { ActivePositionFilters, PositionFilters } from '~/components/position/PositionFilters'
import PositionPagination from '~/components/position/PositionPagination'
import { useListMembership } from '~/hooks/useListMembership'
import { usePositionCatalog } from '~/hooks/usePositionCatalog'
import { useTranslation } from '~/lib/i18n'
import { hasFilters, libraryUrl, noFilters, type LibraryFilters } from '~/lib/positionFilters'
import { addedButton, listSlug, primaryButton, secondaryButton } from '~/lib/studio'
import type { PositionPage } from '~/types/position'
import type { ListSummary, MembershipProps } from '~/types/positionList'

type Props = PositionPage & MembershipProps & { page: number; filters: LibraryFilters }

function PositionsList({ page, positions, pagination, targetListId, memberIds, targetSelection, filters, filterChips }: Props & {
  targetSelection?: string
  filterChips: ReactNode
}) {
  const { t, positionCount, locale } = useTranslation()
  const { signedIn, studioPreferences, lists } = usePage<{ signedIn: boolean; studioPreferences: { position_grid_columns?: number } | null; lists: ListSummary[] }>().props
  const { setMembership, addSelected, processing, pending, cancelRemoval, confirmRemoval } = useListMembership(targetListId)
  const [selectedIds, setSelectedIds] = useState<string[]>([])
  const pageUrl = (page: number) => libraryUrl(filters, page, listSlug(lists, targetSelection) ?? undefined)
  const noMatches = hasFilters(filters) && pagination.count === 0

  function selectPosition(id: string, checked: boolean) {
    setSelectedIds((ids) => checked ? [...ids, id] : ids.filter((selected) => selected !== id))
  }

  return (
    <>
      <header className="sticky top-0 z-20 flex flex-wrap items-center justify-between gap-3 border-b border-studio-border bg-white px-6 py-3">
        <div className="flex min-w-0 flex-wrap items-center gap-3">
          {targetSelection !== undefined ? (
            <>
              <ListSelector label={t('positionLibraryTargetList')} listId={targetSelection} urlFor={(id) => libraryUrl(filters, page, listSlug(lists, id) ?? undefined)} disabled={processing} allowEmpty />
              {targetListId && <Link href={`/lists/${listSlug(lists, targetListId)}`} className={secondaryButton}>{t('positionLibraryViewList')}</Link>}
            </>
          ) : signedIn ? <p className="text-sm text-studio-muted">{t('positionLibraryCreateList')}</p> : (
            <p className="rounded-full border border-studio-border bg-studio-panel px-3 py-1 text-xs text-studio-muted">
              {t('positionLibraryViewingList')} <strong className="text-studio-ink">{t('uiAllPositions')}</strong>
            </p>
          )}
          <p className="rounded-full bg-studio-panel px-2 py-1 font-mono text-xs text-studio-muted tabular-nums" role="status">{positionCount(pagination.count)}</p>
        </div>
        <PositionPagination pagination={pagination} urlFor={pageUrl} />
      </header>
      <main className="space-y-4 p-6">
        <h1 className="border-b border-studio-border pb-3 text-2xl font-bold tracking-tight">{t('uiAllPositions')}</h1>
        {filterChips}
        {selectedIds.length > 0 && (
          <div className="flex flex-wrap items-center gap-3 rounded-xl border border-studio-border bg-studio-panel p-3">
            <span role="status" className="text-sm font-semibold">{t('positionLibrarySelectedCount', { count: selectedIds.length.toLocaleString(locale) })}</span>
            <button type="button" className={primaryButton} disabled={processing} onClick={() => addSelected(selectedIds, () => setSelectedIds([]))}>{t('positionLibraryAddToList')}</button>
            <button type="button" className={secondaryButton} disabled={processing} onClick={() => setSelectedIds([])}>{t('positionLibraryClearSelection')}</button>
          </div>
        )}
        {positions.length > 0 ? (
          <ul className={positionGrid((studioPreferences?.position_grid_columns ?? 4) as PositionGridColumns)}>
            {positions.map((position) => {
              const added = memberIds.includes(position.id)
              const number = position.ordinal_number
              return (
                <PositionCard key={position.id} position={position} targetListId={targetSelection}>
                  {targetListId ? (
                    <div className="ml-auto flex flex-wrap items-center gap-2">
                      <input
                        type="checkbox"
                        aria-label={t('positionLibrarySelectPosition', { number })}
                        checked={selectedIds.includes(position.id)}
                        disabled={processing}
                        onChange={(event) => selectPosition(position.id, event.target.checked)}
                        className="rounded border-studio-border text-studio-primary focus:ring-studio-primary"
                      />
                      <button
                        type="button"
                        aria-label={t(added ? 'positionLibraryRemovePositionFromList' : 'positionLibraryAddPositionToList', { number })}
                        disabled={processing}
                        onClick={() => setMembership(position.id, !added, number)}
                        className={added ? addedButton : secondaryButton}
                      >
                        {added ? '✓' : '＋'} {t(added ? 'positionLibraryAdded' : 'positionLibraryAdd')}
                      </button>
                    </div>
                  ) : targetSelection !== undefined && <AddToLists position={position} compact />}
                </PositionCard>
              )
            })}
          </ul>
        ) : (
          <div className="rounded-xl border border-studio-border bg-white p-8 text-center">
            <p role="status" className="text-sm text-studio-muted">{t(noMatches ? 'positionLibraryNoFilterMatches' : 'positionLibraryEmpty')}</p>
            {noMatches && (
              <Link href={libraryUrl(noFilters, 1, listSlug(lists, targetSelection) ?? undefined)} className="text-sm font-semibold text-studio-primary underline">{t('positionLibraryClearAllFilters')}</Link>
            )}
            {page > 1 && <Link href={pageUrl(1)} className="text-sm font-semibold text-studio-primary underline">{t('positionLibraryFirstPage')}</Link>}
          </div>
        )}
      </main>
      <ConfirmationDialog open={!!pending} title={t('uiRemoveDialogTitle')} description={pending ? t('uiRemoveDialogDescription', pending) : ''} processing={processing} onCancel={cancelRemoval} onConfirm={confirmRemoval} />
    </>
  )
}

export default function Index(props: Props) {
  const { t } = useTranslation()
  const { lists } = usePage<{ lists: ListSummary[] }>().props
  const targetSelection = lists.length ? props.targetListId ?? '' : undefined
  const { catalog, failed, retry } = usePositionCatalog()

  function apply(filters: LibraryFilters) {
    const url = libraryUrl(filters, 1, listSlug(lists, targetSelection) ?? undefined)
    if (url !== libraryUrl(props.filters, props.page, listSlug(lists, targetSelection) ?? undefined)) {
      router.get(url, {}, { preserveScroll: true, preserveState: true })
    }
  }

  const sidebar = catalog ? <PositionFilters catalog={catalog} filters={props.filters} apply={apply} /> : (
    <div role="status" className="text-sm text-studio-muted">
      {failed ? <>{t('positionLibraryFiltersUnavailable')} <button type="button" className="font-semibold underline" onClick={retry}>{t('positionLibraryRetryFilters')}</button></> : t('positionLibraryLoadingFilters')}
    </div>
  )

  return (
    <PositionsLayout targetListId={targetSelection} sidebarContent={sidebar}>
      <Head title={t('positionLibraryTitle')} />
      <PositionsList key={libraryUrl(props.filters, props.page, listSlug(lists, targetSelection) ?? undefined)} {...props} targetSelection={targetSelection}
        filterChips={<ActivePositionFilters catalog={catalog} filters={props.filters} apply={apply} />}
      />
    </PositionsLayout>
  )
}
