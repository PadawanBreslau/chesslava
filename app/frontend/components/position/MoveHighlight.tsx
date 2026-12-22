import type { MoveSquares } from '~/lib/solution'

export default function MoveHighlight({ move }: { move?: MoveSquares }) {
  return move && [move.from, move.to].map((square) => (
    <span key={square} slot={square} aria-hidden="true" className="block h-full w-full bg-amber-400/60" />
  ))
}
