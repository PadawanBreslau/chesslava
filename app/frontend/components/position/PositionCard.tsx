import { Link } from '@inertiajs/react'
import 'gchessboard'
import type { ReactNode } from 'react'

import { sideToMove } from '~/lib/fen'
import { useTranslation } from '~/lib/i18n'
import { studioUrl } from '~/lib/studio'
import type { Position } from '~/types/position'

export const positionGrid = 'grid grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-3 xl:grid-cols-4'

export default function PositionCard({ position, targetListId, children }: {
  position: Position
  targetListId?: string | null
  children?: ReactNode
}) {
  const { t } = useTranslation()

  return (
    <li className="space-y-2 rounded-xl border border-studio-border bg-white p-3 transition-colors hover:border-studio-primary focus-within:border-studio-primary">
      <Link
        href={studioUrl(`/positions/${position.id}`, 1, targetListId)}
        className="block space-y-2 rounded-sm focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-studio-primary"
      >
        <div className="flex flex-wrap items-center justify-between gap-1">
          <h2 className="text-sm font-semibold">{t('positionTitle', { number: position.ordinal_number })}</h2>
          <span className="rounded-full bg-studio-accent px-2 py-0.5 text-xs text-studio-muted">{t(sideToMove(position.fen) === 'White' ? 'positionWhiteToMove' : 'positionBlackToMove')}</span>
        </div>
      </Link>
      <g-chess-board
        aria-label={t('positionTitle', { number: position.ordinal_number })}
        fen={position.fen}
        interactive
        className="block aspect-square w-full overflow-hidden rounded-sm [--square-color-dark:var(--color-studio-board-dark)] [--square-color-light:var(--color-studio-board-light)]"
      />
      {children && <div className="flex justify-end">{children}</div>}
    </li>
  )
}
