import { Head } from '@inertiajs/react'

import { PositionsLayout } from '~/components/PositionsLayout'
import PositionBoard from '~/components/position/PositionBoard'
import PositionMetadata from '~/components/position/PositionMetadata'
import SolutionControls from '~/components/position/SolutionControls'
import { useSolution } from '~/hooks/useSolution'
import { sideToMove } from '~/lib/fen'
import type { Position } from '~/types/position'

export default function Show({ position }: { position: Position }) {
  const solution = useSolution(position.fen, position.solution)

  return (
    <PositionsLayout>
      <Head title={`Position #${position.ordinal_number}`} />
      <header className="sticky top-0 z-10 flex flex-wrap items-center justify-between gap-3 border-b border-studio-border bg-white px-6 py-3">
        <div className="flex items-center gap-3">
          <h1 className="font-mono text-lg font-bold tabular-nums">#{position.ordinal_number}</h1>
          <span className="rounded-full bg-studio-accent px-3 py-1 text-xs font-medium text-studio-muted">
            {sideToMove(solution.fen)} to move
          </span>
        </div>
      </header>
      <main className="p-6 lg:p-8">
        <div className="grid grid-cols-1 items-start gap-6 xl:grid-cols-2">
          <section aria-label="Chessboard and controls" className="flex flex-col gap-4">
            <PositionBoard fen={solution.fen} />
            <SolutionControls solution={solution} />
          </section>
          <section aria-label="Position information and moves" className="flex flex-col gap-5">
            <PositionMetadata position={position} />
            {solution.hasSolution && (
              <section className="flex flex-col gap-3 rounded-xl border border-studio-border bg-white p-5">
                <h2 className="text-base font-semibold">Moves</h2>
                <ol className="flex flex-wrap gap-2 rounded-lg border border-studio-border bg-studio-panel p-3 font-mono text-sm">
                  {solution.moves.map((move, index) => (
                    <li
                      key={`${index}-${move}`}
                      aria-current={index + 1 === solution.step ? 'step' : undefined}
                      className={`rounded px-1.5 py-0.5 ${index + 1 === solution.step ? 'bg-studio-primary font-semibold text-white' : ''}`}
                    >
                      {move}
                    </li>
                  ))}
                </ol>
              </section>
            )}
            <section className="flex flex-col gap-2 rounded-xl border border-studio-border bg-white p-4">
              <h2 className="text-xs font-semibold tracking-wider text-studio-muted uppercase">FEN</h2>
              <code className="break-all font-mono text-xs text-studio-muted">{position.fen}</code>
            </section>
          </section>
        </div>
      </main>
    </PositionsLayout>
  )
}
