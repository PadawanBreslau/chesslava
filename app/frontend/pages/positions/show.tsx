import { Head } from '@inertiajs/react'

import PositionBoard from '~/components/position/PositionBoard'
import PositionMetadata from '~/components/position/PositionMetadata'
import SolutionControls from '~/components/position/SolutionControls'
import { useSolution } from '~/hooks/useSolution'
import type { Position } from '~/types/position'

export default function Show({ position }: { position: Position }) {
  const solution = useSolution(position.fen, position.solution)

  return (
    <>
      <Head title={`Position #${position.ordinal_number}`} />
      <PositionBoard fen={solution.fen} />
      <PositionMetadata position={position} />
      <SolutionControls solution={solution} />
    </>
  )
}
