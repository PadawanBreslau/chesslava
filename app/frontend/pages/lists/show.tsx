import { Head, Link, useForm } from '@inertiajs/react'

import { PositionsLayout } from '~/components/PositionsLayout'
import ListDialog from '~/components/lists/ListDialog'
import ListSelector from '~/components/lists/ListSelector'
import PositionCard, { positionGrid } from '~/components/position/PositionCard'
import PositionPagination from '~/components/position/PositionPagination'
import { useListMembership } from '~/hooks/useListMembership'
import { positionCount, primaryButton, secondaryButton, studioUrl } from '~/lib/studio'
import type { PositionPage } from '~/types/position'
import type { PositionList } from '~/types/positionList'

type ListPage = PositionPage & { list: PositionList; levels: string[]; subcategories: string[] }

function ArchiveButton({ list }: { list: PositionList }) {
  const form = useForm({})

  return (
    <button
      type="button"
      className={secondaryButton}
      disabled={form.processing}
      onClick={() => {
        if (window.confirm(`Archive “${list.name}”? It will no longer appear in My lists.`)) form.delete(`/lists/${list.id}`)
      }}
    >
      Archive list
    </button>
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
  const { setMembership, processing } = useListMembership(list.id)
  const libraryUrl = studioUrl('/positions', 1, list.id)

  return (
    <>
      <header className="sticky top-0 z-10 flex flex-wrap items-center justify-between gap-3 border-b border-studio-border bg-white px-6 py-3">
        <div className="flex min-w-0 flex-wrap items-center gap-3">
          <ListSelector label="Viewing list" listId={list.id} urlFor={(id) => `/lists/${id}`} disabled={processing} />
          <p className="font-mono text-xs text-studio-muted tabular-nums" role="status">{positionCount(pagination.count)}</p>
        </div>
        <Link href={libraryUrl} className={secondaryButton}>＋ Add more</Link>
      </header>
      <main className="space-y-4 p-6">
        <section className="space-y-3 border-b border-studio-border pb-4">
          <div className="flex flex-wrap items-center justify-between gap-3">
            <h1 className="min-w-0 text-2xl font-bold tracking-tight wrap-anywhere">{list.name}</h1>
            <div className="flex flex-wrap gap-2">
              <ListDialog list={list} />
              <ArchiveButton list={list} />
            </div>
          </div>
          {list.description && <p className="text-sm wrap-anywhere whitespace-pre-wrap text-studio-muted">{list.description}</p>}
          <div className="flex flex-wrap gap-3">
            <Tags label="Levels" names={levels} />
            <Tags label="Subcategories" names={subcategories} />
          </div>
        </section>
        {positions.length > 0 ? (
          <ul className={positionGrid}>
            {positions.map((position) => (
              <PositionCard key={position.id} position={position} targetListId={list.id}>
                <button
                  type="button"
                  aria-label={`Remove position #${position.ordinal_number} from list`}
                  className={secondaryButton}
                  disabled={processing}
                  onClick={() => setMembership(position.id, false)}
                >
                  Remove
                </button>
              </PositionCard>
            ))}
          </ul>
        ) : (
          <div className="space-y-4 rounded-xl border border-studio-border bg-white p-8 text-center">
            <p className="text-sm text-studio-muted">{pagination.count ? 'No positions on this page.' : 'This list has no positions yet.'}</p>
            {pagination.count === 0 && <Link href={libraryUrl} className={primaryButton}>Browse puzzle library</Link>}
          </div>
        )}
        <PositionPagination pagination={pagination} urlFor={(page) => studioUrl(`/lists/${list.id}`, page)} />
      </main>
    </>
  )
}

export default function Show(props: ListPage | { list: null }) {
  return (
    <PositionsLayout viewedListId={props.list?.id} targetListId={props.list?.id}>
      <Head title={props.list?.name ?? 'My lists'} />
      {props.list ? <ListPositions key={props.list.id} {...props} /> : (
        <main className="space-y-4 p-6">
          <h1 className="border-b border-studio-border pb-3 text-2xl font-bold tracking-tight">My lists</h1>
          <div className="rounded-xl border border-studio-border bg-white p-8 text-center text-sm text-studio-muted">
            You don’t have any lists yet. Create a list to start saving positions.
          </div>
        </main>
      )}
    </PositionsLayout>
  )
}
