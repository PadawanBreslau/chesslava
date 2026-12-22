import { Link } from '@inertiajs/react'
import 'gchessboard'
import type { ReactNode } from 'react'

import MoveHighlight from '~/components/position/MoveHighlight'
import SolutionControls from '~/components/position/SolutionControls'
import { useSolution } from '~/hooks/useSolution'
import { sideToMove } from '~/lib/fen'
import { useTranslation } from '~/lib/i18n'
import { studioUrl } from '~/lib/studio'
import type { Position } from '~/types/position'

export const positionGrid = 'grid grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-3 xl:grid-cols-4'

export default function PositionCard({ position, targetListId, playback = false, children }: {
  position: Position
  targetListId?: string | null
  playback?: boolean
  children?: ReactNode
}) {
  const { t } = useTranslation()
  const solution = useSolution(position.fen, playback ? position.solution : null)

  return (
    <li className="space-y-2 rounded-xl border border-studio-border bg-white p-3 transition-colors hover:border-studio-primary focus-within:border-studio-primary">
      <Link
        href={studioUrl(`/positions/${position.id}`, 1, targetListId)}
        className="block space-y-2 rounded-sm focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-studio-primary"
      >
        <div className="flex flex-wrap items-center justify-between gap-1">
          <h2 className="text-sm font-semibold">{t('positionTitle', { number: position.ordinal_number })}</h2>
          <span className="rounded-full bg-studio-accent px-2 py-0.5 text-xs text-studio-muted">{t(sideToMove(solution.fen) === 'White' ? 'positionWhiteToMove' : 'positionBlackToMove')}</span>
        </div>
        <g-chess-board
          aria-hidden="true"
          fen={solution.fen}
          className="pointer-events-none block aspect-square w-full overflow-hidden rounded-sm [--square-color-dark:var(--color-studio-board-dark)] [--square-color-light:var(--color-studio-board-light)]"
        >
          <MoveHighlight move={solution.lastMove} />
        </g-chess-board>
      </Link>
      {(playback || children) && (
        <div className={`flex flex-wrap items-center gap-2 ${playback ? 'justify-between' : 'justify-end'}`}>
          {playback && <SolutionControls solution={solution} compact />}
          {children}
        </div>
      )}
    </li>
  )
}
