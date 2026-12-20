import { Chessboard } from 'react-chessboard'

import { sideToMove } from '~/lib/fen'

type Props = { fen: string }

export default function PositionBoard({ fen }: Props) {
  return (
    <div style={{ maxWidth: 480 }}>
      <Chessboard options={{ position: fen, allowDragging: false, id: 'position-board' }} />
      <p>{sideToMove(fen)} to move</p>
    </div>
  )
}
