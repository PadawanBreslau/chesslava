import 'gchessboard'

import MoveHighlight from '~/components/position/MoveHighlight'
import { sideToMove } from '~/lib/fen'
import { useTranslation } from '~/lib/i18n'
import type { MoveSquares } from '~/lib/solution'

type Props = { fen: string; lastMove?: MoveSquares }

export default function PositionBoard({ fen, lastMove }: Props) {
  const { t } = useTranslation()

  return (
    <div className="flex flex-col gap-3 rounded-xl border border-studio-border bg-white p-4">
      <g-chess-board
        fen={fen}
        className="block aspect-square w-full overflow-hidden rounded-lg [--square-color-dark:var(--color-studio-board-dark)] [--square-color-light:var(--color-studio-board-light)]"
      >
        <MoveHighlight move={lastMove} />
      </g-chess-board>
      <p className="text-center text-sm font-medium text-studio-muted">{t(sideToMove(fen) === 'White' ? 'positionWhiteToMove' : 'positionBlackToMove')}</p>
    </div>
  )
}
