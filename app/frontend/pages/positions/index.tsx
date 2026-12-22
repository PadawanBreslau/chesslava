import { Head, Link } from '@inertiajs/react'
import 'gchessboard'
import { useEffect, useState } from 'react'

import SessionMenuItem from '~/components/SessionMenuItem'
import { sideToMove } from '~/lib/fen'
import type { Position } from '~/types/position'

type Pagination = {
  page: number
  pages: number
  count: number
  previous: number | null
  next: number | null
}

type Catalog = { positions: Position[]; pagination: Pagination }

const pageUrl = (page: number) => page === 1 ? '/positions' : `/positions?page=${page}`

function Sidebar() {
  return (
    <aside className="flex shrink-0 flex-col gap-6 border-b border-studio-border bg-studio-panel p-6 lg:min-h-screen lg:w-64 lg:border-r lg:border-b-0">
      <header className="flex items-center gap-2">
        <span aria-hidden="true" className="grid size-8 place-items-center rounded-lg bg-studio-primary text-lg text-white">♞</span>
        <div>
          <p className="text-sm font-bold">Chesslava</p>
          <p className="text-xs text-studio-muted">Puzzle Studio</p>
        </div>
      </header>
      <nav aria-label="Workspace navigation" className="space-y-2">
        <p className="text-xs font-medium tracking-wider text-studio-muted uppercase">Puzzle Library</p>
        <Link href="/positions" aria-current="true" className="block rounded-xl border border-studio-border bg-white px-3 py-2 text-sm font-semibold text-studio-primary hover:bg-studio-accent">
          All positions
        </Link>
      </nav>
      <div className="mt-auto border-t border-studio-border pt-4">
        <SessionMenuItem />
      </div>
    </aside>
  )
}

function PageLink({ page, label, primary }: { page: number | null; label: string; primary?: boolean }) {
  const classes = 'rounded-full border px-4 py-2 text-sm font-semibold'

  if (page === null) {
    return <button type="button" disabled className={`${classes} border-studio-border text-studio-muted opacity-60`}>{label}</button>
  }

  return (
    <Link href={pageUrl(page)} className={`${classes} ${primary ? 'border-studio-primary bg-studio-primary text-white hover:bg-studio-ink' : 'border-studio-border hover:bg-studio-panel'}`}>
      {label}
    </Link>
  )
}

function Toolbar({ pagination }: { pagination?: Pagination }) {
  return (
    <header className="sticky top-0 z-10 flex flex-wrap items-center justify-between gap-3 border-b border-studio-border bg-white px-6 py-3">
      <div className="flex flex-wrap items-center gap-3">
        <p className="rounded-full border border-studio-border bg-studio-panel px-3 py-1 text-xs text-studio-muted">
          Viewing list: <strong className="text-studio-ink">All positions</strong>
        </p>
        {pagination && (
          <p className="font-mono text-xs text-studio-muted tabular-nums">
            {pagination.count.toLocaleString()} {pagination.count === 1 ? 'position' : 'positions'}
          </p>
        )}
      </div>
      {pagination && pagination.pages > 1 && pagination.page <= pagination.pages && (
        <nav aria-label="Position pages" className="flex flex-wrap items-center gap-2">
          <PageLink page={pagination.previous} label="Previous" />
          <span className="px-1 font-mono text-xs text-studio-muted tabular-nums">Page {pagination.page} of {pagination.pages}</span>
          <PageLink page={pagination.next} label="Next" primary />
        </nav>
      )}
    </header>
  )
}

function PositionCard({ position }: { position: Position }) {
  return (
    <li>
      <Link
        href={`/positions/${position.id}`}
        className="block space-y-2 rounded-xl border border-studio-border bg-white p-3 transition-colors hover:border-studio-primary focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-studio-primary"
      >
        <div className="flex flex-wrap items-center justify-between gap-1">
          <h2 className="text-sm font-semibold">Position #{position.ordinal_number}</h2>
          <span className="rounded-full bg-studio-accent px-2 py-0.5 text-xs text-studio-muted">{sideToMove(position.fen)} to move</span>
        </div>
        <g-chess-board
          aria-hidden="true"
          fen={position.fen}
          className="pointer-events-none block aspect-square w-full overflow-hidden rounded-sm [--square-color-dark:var(--color-studio-board-dark)] [--square-color-light:var(--color-studio-board-light)]"
        />
      </Link>
    </li>
  )
}

function PositionsList({ page }: { page: number }) {
  const [catalog, setCatalog] = useState<Catalog | 'error'>()

  useEffect(() => {
    const controller = new AbortController()

    fetch(`/api/v1/positions?page=${page}`, {
      headers: { Accept: 'application/json' },
      signal: controller.signal,
    })
      .then((response) => {
        if (!response.ok) throw new Error('Could not load positions')
        return response.json() as Promise<Catalog>
      })
      .then((data) => {
        if (!controller.signal.aborted) setCatalog(data)
      })
      .catch(() => {
        if (!controller.signal.aborted) setCatalog('error')
      })

    return () => controller.abort()
  }, [page])

  const data = catalog === 'error' ? undefined : catalog

  return (
    <div className="min-w-0 flex-1">
      <Toolbar pagination={data?.pagination} />
      <main className="space-y-4 p-6">
        <h1 className="border-b border-studio-border pb-3 text-2xl font-bold tracking-tight">All positions</h1>
        {catalog === undefined && <p role="status" className="text-sm text-studio-muted">Loading positions…</p>}
        {catalog === 'error' && (
          <div className="rounded-xl border border-studio-border bg-white p-6 text-sm">
            <p role="alert">Could not load positions.</p>
            <a href={pageUrl(page)} className="font-semibold text-studio-primary underline">Try again</a>
            {page > 1 && <Link href="/positions" className="ml-3 font-semibold text-studio-primary underline">Go to first page</Link>}
          </div>
        )}
        {data && (data.positions.length > 0 ? (
          <ul className="grid grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-3 xl:grid-cols-4">
            {data.positions.map((position) => <PositionCard key={position.id} position={position} />)}
          </ul>
        ) : (
          <div className="rounded-xl border border-studio-border bg-white p-8 text-center">
            <p role="status" className="text-sm text-studio-muted">No positions to display.</p>
            {page > 1 && <Link href="/positions" className="text-sm font-semibold text-studio-primary underline">Go to first page</Link>}
          </div>
        ))}
      </main>
    </div>
  )
}

export default function Index({ page }: { page: number }) {
  return (
    <div className="flex min-h-screen flex-col bg-studio-bg text-studio-ink antialiased lg:flex-row">
      <Head title="Positions" />
      <Sidebar />
      <PositionsList key={page} page={page} />
    </div>
  )
}
