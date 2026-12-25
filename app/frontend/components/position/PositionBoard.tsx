import 'gchessboard'

import MoveHighlight from '~/components/position/MoveHighlight'
import TurnIndicator from '~/components/position/TurnIndicator'
import { sideToMove } from '~/lib/fen'
import type { MoveSquares } from '~/lib/solution'

type Props = { fen: string; lastMove?: MoveSquares; compact?: boolean }

export default function PositionBoard({ fen, lastMove, compact = false }: Props) {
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
      <div className="flex justify-center">
        <TurnIndicator side={sideToMove(fen)} />
      </div>
    </div>
  )
}
