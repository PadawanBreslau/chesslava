import { Link } from '@inertiajs/react'
import type { ReactNode } from 'react'

import SessionMenuItem from '~/components/SessionMenuItem'

export function PositionsLayout({ children }: { children: ReactNode }) {
  return (
    <div className="flex min-h-screen flex-col bg-studio-bg text-studio-ink antialiased lg:flex-row">
      <Sidebar />
      <div className="min-w-0 flex-1">{children}</div>
    </div>
  )
}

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
        <Link href="/positions" className="block rounded-xl border border-studio-border bg-white px-3 py-2 text-sm font-semibold text-studio-primary hover:bg-studio-accent">
          All positions
        </Link>
      </nav>
      <div className="mt-auto border-t border-studio-border pt-4">
        <SessionMenuItem />
      </div>
    </aside>
  )
}
