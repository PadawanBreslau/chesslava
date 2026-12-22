import { Head } from '@inertiajs/react'

import { PositionsLayout } from '~/components/PositionsLayout'
import PositionBoard from '~/components/position/PositionBoard'
import PositionMetadata from '~/components/position/PositionMetadata'
import SolutionControls from '~/components/position/SolutionControls'
import { useSolution } from '~/hooks/useSolution'
import type { Position } from '~/types/position'

export default function Show({ position }: { position: Position }) {
  const solution = useSolution(position.fen, position.solution)

  return (
    <PositionsLayout>
      <Head title={`Position #${position.ordinal_number}`} />
      <header className="flex items-center justify-between border-b border-studio-border bg-white px-6 py-3">
        <h1 className="font-mono text-lg font-bold tabular-nums">Position #{position.ordinal_number}</h1>
      </header>
      <main className="space-y-6 p-6">
        <PositionBoard fen={solution.fen} />
        <PositionMetadata position={position} />
        <SolutionControls solution={solution} />
      </main>
    </PositionsLayout>
  )
}
