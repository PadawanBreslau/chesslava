import 'gchessboard'

import { sideToMove } from '~/lib/fen'

type Props = { fen: string }

export default function PositionBoard({ fen }: Props) {
  return (
    <div className="flex flex-col gap-3 rounded-xl border border-studio-border bg-white p-4">
      <g-chess-board
        fen={fen}
        className="block aspect-square w-full overflow-hidden rounded-lg [--square-color-dark:var(--color-studio-board-dark)] [--square-color-light:var(--color-studio-board-light)]"
      />
      <p className="text-center text-sm font-medium text-studio-muted">{sideToMove(fen)} to move</p>
    </div>
  )
}
