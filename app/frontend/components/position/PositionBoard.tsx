import 'gchessboard'

import { sideToMove } from '~/lib/fen'

type Props = { fen: string }

export default function PositionBoard({ fen }: Props) {
  return (
    <div style={{ maxWidth: 480 }}>
      <g-chess-board fen={fen} />
      <p>{sideToMove(fen)} to move</p>
    </div>
  )
}
