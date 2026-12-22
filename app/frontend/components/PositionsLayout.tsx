import { Link, usePage } from '@inertiajs/react'
import type { ReactNode } from 'react'

import SessionMenuItem from '~/components/SessionMenuItem'
import ListDialog from '~/components/lists/ListDialog'
import { positionCount, studioUrl } from '~/lib/studio'
import type { ListSummary } from '~/types/positionList'

export function PositionsLayout({ children, sidebarContent, viewedListId, targetListId }: {
  children: ReactNode
  sidebarContent?: ReactNode
  viewedListId?: string
  targetListId?: string | null
}) {
  return (
    <div className="flex min-h-screen flex-col bg-studio-bg text-studio-ink antialiased lg:flex-row">
      <Sidebar viewedListId={viewedListId} targetListId={targetListId}>{sidebarContent}</Sidebar>
      <div className="min-w-0 flex-1">{children}</div>
    </div>
  )
}

function Sidebar({ children, viewedListId, targetListId }: { children?: ReactNode; viewedListId?: string; targetListId?: string | null }) {
  const { signedIn, lists } = usePage<{ signedIn: boolean; lists: ListSummary[] }>().props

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
        <Link href={studioUrl('/positions', 1, targetListId)} className="block rounded-xl border border-studio-border bg-white px-3 py-2 text-sm font-semibold text-studio-primary hover:bg-studio-accent">
          All positions
        </Link>
      </nav>
      {signedIn && (
        <nav aria-label="My lists" className="space-y-2">
          <div className="flex flex-wrap items-center justify-between gap-1">
            <Link href="/lists" className="text-xs font-medium tracking-wider text-studio-muted uppercase hover:underline">My lists</Link>
            <ListDialog />
          </div>
          {lists.length > 0 ? (
            <ul className="space-y-1">
              {lists.map((list) => (
                <li key={list.id}>
                  <Link
                    href={`/lists/${list.id}`}
                    aria-current={list.id === viewedListId ? 'page' : undefined}
                    className={`flex items-center justify-between gap-2 rounded-lg border px-3 py-2 text-sm hover:bg-studio-accent ${list.id === viewedListId ? 'border-studio-primary bg-studio-accent font-semibold text-studio-primary' : 'border-transparent'}`}
                  >
                    <span className="min-w-0 wrap-anywhere">{list.name}</span>
                    <span aria-label={positionCount(list.position_count)} className="shrink-0 rounded-full bg-white px-2 font-mono text-xs text-studio-muted">{list.position_count}</span>
                  </Link>
                </li>
              ))}
            </ul>
          ) : <p className="text-sm text-studio-muted">No lists yet.</p>}
        </nav>
      )}
      {children}
      <div className="mt-auto border-t border-studio-border pt-4">
        <SessionMenuItem />
      </div>
    </aside>
  )
}
