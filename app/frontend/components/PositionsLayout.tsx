import { Link, usePage } from '@inertiajs/react'
import type { ReactNode } from 'react'

import SessionMenuItem from '~/components/SessionMenuItem'
import ListDialog from '~/components/lists/ListDialog'
import { boardThemeStyle, type StudioPreferences } from '~/lib/boardThemes'
import { useTranslation } from '~/lib/i18n'
import { listSlug, studioUrl } from '~/lib/studio'
import type { ListSummary } from '~/types/positionList'

export function PositionsLayout({ children, sidebarContent, viewedListId, targetListId }: {
  children: ReactNode
  sidebarContent?: ReactNode
  viewedListId?: string
  targetListId?: string | null
}) {
  const { studioPreferences } = usePage<StudioPreferences>().props

  return (
    <div
      style={boardThemeStyle(studioPreferences?.board_theme)}
      className="flex min-h-screen flex-col bg-studio-bg pb-[calc(4rem+env(safe-area-inset-bottom))] text-studio-ink antialiased lg:flex-row lg:pb-0"
    >
      <Sidebar viewedListId={viewedListId} targetListId={targetListId}>{sidebarContent}</Sidebar>
      <div className="min-w-0 flex-1">{children}</div>
    </div>
  )
}

function Sidebar({ children, viewedListId, targetListId }: { children?: ReactNode; viewedListId?: string; targetListId?: string | null }) {
  const { component, props: { signedIn, lists } } = usePage<{ signedIn: boolean; lists: ListSummary[] }>()
  const { t } = useTranslation()
  const settingsActive = component === 'settings/show'

  return (
    <aside className="flex shrink-0 flex-col border-b border-studio-border bg-studio-panel lg:sticky lg:top-0 lg:h-dvh lg:w-64 lg:self-start lg:border-r lg:border-b-0">
      <div className="min-h-0 flex-1 space-y-6 p-6 lg:overflow-y-auto">
        <Link href="/" className="flex items-center gap-2 rounded-lg focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-studio-primary">
          <span aria-hidden="true" className="grid size-8 place-items-center rounded-lg bg-studio-primary text-lg text-white">♞</span>
          <div>
            <p className="text-sm font-bold">Chesslava</p>
            <p className="text-xs text-studio-muted">{t('uiPuzzleStudio')}</p>
          </div>
        </Link>
        <nav aria-label={t('uiWorkspaceNavigation')} className="space-y-2">
          <p className="text-xs font-medium tracking-wider text-studio-muted uppercase">{t('uiPuzzleLibrary')}</p>
          <Link href={studioUrl('/positions', 1, listSlug(lists, targetListId))} className="block rounded-xl border border-studio-border bg-white px-3 py-2 text-sm font-semibold text-studio-primary hover:bg-studio-accent">
            {t('uiAllPositions')}
          </Link>
        </nav>
        {signedIn && <MyLists lists={lists} viewedListId={viewedListId} />}
        {children}
      </div>
      <nav
        aria-label={t('uiAccountNavigation')}
        className="fixed inset-x-0 bottom-0 z-20 flex shrink-0 gap-1 border-t border-studio-border bg-studio-panel px-4 pt-2 pb-[calc(0.5rem+env(safe-area-inset-bottom))] *:flex-1 lg:static lg:mx-6 lg:flex-col lg:px-0 lg:py-4 lg:*:flex-none"
      >
        {signedIn && (
          <Link
            href="/settings"
            aria-current={settingsActive ? 'page' : undefined}
            className={`flex items-center justify-center gap-2 rounded-lg border px-3 py-2 text-sm font-semibold hover:bg-studio-accent lg:justify-start ${settingsActive ? 'border-studio-primary bg-white text-studio-primary' : 'border-transparent text-studio-muted'}`}
          >
            <span aria-hidden="true">⚙</span>
            {t('uiSettings')}
          </Link>
        )}
        <SessionMenuItem />
      </nav>
    </aside>
  )
}

function MyLists({ lists, viewedListId }: { lists: ListSummary[]; viewedListId?: string }) {
  const { t, positionCount } = useTranslation()

  return (
    <nav aria-label={t('uiMyLists')} className="space-y-2">
      <div className="flex flex-wrap items-center justify-between gap-1">
        <Link href="/lists" className="text-xs font-medium tracking-wider text-studio-muted uppercase hover:underline">{t('uiMyLists')}</Link>
        <ListDialog />
      </div>
      {lists.length > 0 ? (
        <ul className="space-y-1">
          {lists.map((list) => (
            <li key={list.id}>
              <Link
                href={`/lists/${list.slug}`}
                aria-current={list.id === viewedListId ? 'page' : undefined}
                className={`flex items-center justify-between gap-2 rounded-lg border px-3 py-2 text-sm hover:bg-studio-accent ${list.id === viewedListId ? 'border-studio-primary bg-studio-accent font-semibold text-studio-primary' : 'border-transparent'}`}
              >
                <span className="min-w-0 wrap-anywhere">{list.name}</span>
                <span aria-label={positionCount(list.position_count)} className="shrink-0 rounded-full bg-white px-2 font-mono text-xs text-studio-muted">{list.position_count}</span>
              </Link>
            </li>
          ))}
        </ul>
      ) : <p className="text-sm text-studio-muted">{t('uiNoLists')}</p>}
    </nav>
  )
}
