import { Head, Link, useForm, usePage } from '@inertiajs/react'
import { useState } from 'react'

import { PositionsLayout } from '~/components/PositionsLayout'
import ConfirmationDialog from '~/components/ConfirmationDialog'
import ExportWorksheetDialog from '~/components/lists/ExportWorksheetDialog'
import ListDialog from '~/components/lists/ListDialog'
import ListSelector from '~/components/lists/ListSelector'
import PositionCard, { positionGrid, type PositionGridColumns } from '~/components/position/PositionCard'
import PositionPagination from '~/components/position/PositionPagination'
import { useListMembership } from '~/hooks/useListMembership'
import { useTranslation } from '~/lib/i18n'
import { listSlug, primaryButton, secondaryButton, studioUrl } from '~/lib/studio'
import type { PositionPage } from '~/types/position'
import type { ListSummary, PositionList } from '~/types/positionList'

type ListPage = PositionPage & { list: PositionList; levels: string[]; subcategories: string[] }

function ArchiveButton({ list }: { list: PositionList }) {
  const form = useForm({})
  const { t } = useTranslation()
  const [open, setOpen] = useState(false)

  return (
    <>
      <button type="button" className={secondaryButton} disabled={form.processing} onClick={() => setOpen(true)}>
        {t('uiArchiveList')}
      </button>
      <ConfirmationDialog open={open} title={t('uiArchiveDialogTitle')} description={t('uiArchiveConfirmation', { name: list.name })}
        processing={form.processing} onCancel={() => setOpen(false)} onConfirm={() => {
          if (!form.processing) form.delete(`/lists/${list.slug}`, { onSuccess: () => setOpen(false) })
        }} />
    </>
  )
}

function Tags({ label, names }: { label: string; names: string[] }) {
  if (!names.length) return null

  return (
    <div className="flex flex-wrap items-center gap-2 text-xs">
      <span className="font-semibold tracking-wider text-studio-muted uppercase">{label}:</span>
      {names.map((name) => <span key={name} className="rounded-full bg-studio-accent px-2 py-1">{name}</span>)}
    </div>
  )
}

function ListPositions({ list, positions, pagination, levels, subcategories }: ListPage) {
  const { setMembership, processing, pending, cancelRemoval, confirmRemoval } = useListMembership(list.id)
  const { t, positionCount } = useTranslation()
  const { studioPreferences, lists } = usePage<{ studioPreferences: { position_grid_columns?: number } | null; lists: ListSummary[] }>().props
  const libraryUrl = studioUrl('/positions', 1, list.slug)

  return (
    <>
      <header className="sticky top-0 z-20 flex flex-wrap items-center justify-between gap-3 border-b border-studio-border bg-white px-6 py-3">
        <div className="flex min-w-0 flex-wrap items-center gap-3">
          <ListSelector label={t('uiViewingList')} listId={list.id} urlFor={(id) => `/lists/${listSlug(lists, id)}`} disabled={processing} />
          <p className="font-mono text-xs text-studio-muted tabular-nums" role="status">{positionCount(pagination.count)}</p>
        </div>
        <div className="flex flex-wrap gap-2">
          <Link href={libraryUrl} className={secondaryButton}>＋ {t('uiAddMore')}</Link>
        </div>
      </header>
      <main className="space-y-4 p-6">
        <section className="space-y-3 border-b border-studio-border pb-4">
          <div className="flex flex-wrap items-center justify-between gap-3">
            <h1 className="min-w-0 text-2xl font-bold tracking-tight wrap-anywhere">{list.name}</h1>
            <div className="flex flex-wrap gap-2">
              <ListDialog list={list} />
              <ExportWorksheetDialog list={list} count={pagination.count} />
              <ArchiveButton list={list} />
            </div>
          </div>
          {list.description && <p className="text-sm wrap-anywhere whitespace-pre-wrap text-studio-muted">{list.description}</p>}
          <div className="flex flex-wrap gap-3">
            <Tags label={t('uiLevels')} names={levels} />
            <Tags label={t('uiSubcategories')} names={subcategories} />
          </div>
        </section>
        {positions.length > 0 ? (
          <ul className={positionGrid((studioPreferences?.position_grid_columns ?? 4) as PositionGridColumns)}>
            {positions.map((position) => (
              <PositionCard key={position.id} position={position} targetListId={list.id}>
                <button
                  type="button"
                  aria-label={t('uiRemovePosition', { number: position.ordinal_number })}
                  className={secondaryButton}
                  disabled={processing}
                  onClick={() => setMembership(position.id, false, position.ordinal_number)}
                >
                  {t('uiRemove')}
                </button>
              </PositionCard>
            ))}
          </ul>
        ) : (
          <div className="space-y-4 rounded-xl border border-studio-border bg-white p-8 text-center">
            <p className="text-sm text-studio-muted">{t(pagination.count ? 'uiNoPositionsOnPage' : 'uiEmptyList')}</p>
            {pagination.count === 0 && <Link href={libraryUrl} className={primaryButton}>{t('uiBrowseLibrary')}</Link>}
          </div>
        )}
        <PositionPagination pagination={pagination} urlFor={(page) => studioUrl(`/lists/${list.slug}`, page)} />
      </main>
      <ConfirmationDialog open={!!pending} title={t('uiRemoveDialogTitle')} description={pending ? t('uiRemoveDialogDescription', pending) : ''} processing={processing} onCancel={cancelRemoval} onConfirm={confirmRemoval} />
    </>
  )
}

export default function Show(props: ListPage | { list: null }) {
  const { t } = useTranslation()

  return (
    <PositionsLayout viewedListId={props.list?.id} targetListId={props.list?.id}>
      <Head title={props.list?.name ?? t('uiMyLists')} />
      {props.list ? <ListPositions key={props.list.id} {...props} /> : (
        <main className="space-y-4 p-6">
          <h1 className="border-b border-studio-border pb-3 text-2xl font-bold tracking-tight">{t('uiMyLists')}</h1>
          <div className="rounded-xl border border-studio-border bg-white p-8 text-center text-sm text-studio-muted">
            {t('uiEmptyMyLists')}
          </div>
        </main>
      )}
    </PositionsLayout>
  )
}
