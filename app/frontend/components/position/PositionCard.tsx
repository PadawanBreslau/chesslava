import { Link, usePage } from '@inertiajs/react'
import 'gchessboard'
import type { ReactNode } from 'react'

import MoveHighlight from '~/components/position/MoveHighlight'
import SolutionControls from '~/components/position/SolutionControls'
import TurnIndicator from '~/components/position/TurnIndicator'
import { useSolution } from '~/hooks/useSolution'
import { sideToMove } from '~/lib/fen'
import { figurineMove, localizedMove } from '~/lib/solution'
import { useTranslation } from '~/lib/i18n'
import { studioUrl } from '~/lib/studio'
import type { Position } from '~/types/position'

export type PositionGridColumns = 2 | 3 | 4 | 5 | 6 | 7 | 8

const positionGridColumns: Record<PositionGridColumns, string> = {
  2: 'grid-cols-1 sm:grid-cols-2',
  3: 'grid-cols-1 sm:grid-cols-2 lg:grid-cols-3',
  4: 'grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 xl:grid-cols-4',
  5: 'grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 xl:grid-cols-5',
  6: 'grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 xl:grid-cols-6',
  7: 'grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 xl:grid-cols-7',
  8: 'grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 xl:grid-cols-8',
}

export function positionGrid(columns: PositionGridColumns = 4) {
  return `grid gap-4 ${positionGridColumns[columns]}`
}

export default function PositionCard({ position, targetListId, children }: {
  position: Position
  targetListId?: string | null
  children?: ReactNode
}) {
  const { locale, t } = useTranslation()
  const { studioPreferences } = usePage<{ studioPreferences: { notation: 'letters' | 'figurine' } | null }>().props
  const solution = useSolution(position.fen, position.solution)
  const firstMove = solution.firstMove
    ? studioPreferences?.notation === 'figurine' ? figurineMove(solution.firstMove) : localizedMove(solution.firstMove, locale)
    : null

  return (
    <li className="flex flex-col gap-2 rounded-xl border border-studio-border bg-white p-3 transition-colors duration-100 ease-out hover:border-studio-primary focus-within:border-studio-primary">
      <Link
        href={studioUrl(`/positions/${position.id}`, 1, targetListId)}
        className="block space-y-2 rounded-lg focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-studio-primary"
      >
        <div className="relative flex flex-wrap items-center justify-between gap-1">
          <h2 className="text-sm font-semibold tabular-nums">{t('positionTitle', { number: position.ordinal_number })}</h2>
          {position.average_vote !== null && <AverageRating average={position.average_vote} locale={locale} label={t('positionAverageRatingLabel')} />}
          <TurnIndicator side={sideToMove(solution.fen)} compact />
        </div>
        <g-chess-board
          aria-hidden="true"
          fen={solution.fen}
          className="pointer-events-none block aspect-square w-full overflow-hidden rounded-lg [--inner-border-color:var(--color-studio-border)] [--square-color-dark:var(--color-studio-board-dark)] [--square-color-light:var(--color-studio-board-light)]"
        >
          <MoveHighlight move={solution.lastMove} />
        </g-chess-board>
      </Link>
      <div className="relative mt-auto flex flex-wrap items-center justify-between gap-2 pt-1">
        <SolutionControls solution={solution} compact />
        {firstMove && (
          <button
            type="button"
            aria-label={firstMove}
            title={firstMove}
            onClick={() => solution.goTo(1)}
            className="absolute left-1/2 -translate-x-1/2 rounded px-1.5 py-0.5 font-mono text-sm text-studio-muted hover:bg-studio-accent focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-studio-primary"
          >
            {firstMove}
          </button>
        )}
        {children}
      </div>
    </li>
  )
}

function AverageRating({ average, locale, label }: { average: number; locale: string; label: string }) {
  return (
    <span aria-label={`${label}: ${average.toFixed(1)} / 5`} className="inline-flex items-center gap-1 text-sm font-semibold text-amber-600">
      <span aria-hidden="true" className="relative inline-block tracking-tight">
        <span className="text-studio-border">★★★★★</span>
        <span className="absolute inset-y-0 left-0 overflow-hidden whitespace-nowrap" style={{ width: `${average / 5 * 100}%` }}>★★★★★</span>
      </span>
      <span>{new Intl.NumberFormat(locale, { minimumFractionDigits: 1, maximumFractionDigits: 1 }).format(average)}</span>
    </span>
  )
}
