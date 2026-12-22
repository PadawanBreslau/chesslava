import { Head } from '@inertiajs/react'

import SessionMenuItem from '~/components/SessionMenuItem'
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
      <nav aria-label="Account navigation" className="flex justify-end border-b border-studio-border px-6 py-2">
        <SessionMenuItem />
      </nav>
      <PositionBoard fen={solution.fen} />
      <PositionMetadata position={position} />
      <SolutionControls solution={solution} />
    </>
  )
}
