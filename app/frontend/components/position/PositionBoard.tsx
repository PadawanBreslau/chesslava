import 'gchessboard'

import MoveHighlight from '~/components/position/MoveHighlight'
import { sideToMove } from '~/lib/fen'
import { useTranslation } from '~/lib/i18n'
import type { MoveSquares } from '~/lib/solution'

type Props = { fen: string; lastMove?: MoveSquares; compact?: boolean }

export default function PositionBoard({ fen, lastMove, compact = false }: Props) {
  const { t } = useTranslation()
  const board = (
    <g-chess-board
      fen={fen}
      className="block aspect-square w-full overflow-hidden rounded-lg [--square-color-dark:var(--color-studio-board-dark)] [--square-color-light:var(--color-studio-board-light)]"
    >
      <MoveHighlight move={lastMove} />
    </g-chess-board>
  )

  if (compact) return board

  return (
    <div className="flex flex-col gap-3 rounded-xl border border-studio-border bg-white p-4">
      {board}
      <p className="text-center text-sm font-medium text-studio-muted">{t(sideToMove(fen) === 'White' ? 'positionWhiteToMove' : 'positionBlackToMove')}</p>
    </div>
  )
}
