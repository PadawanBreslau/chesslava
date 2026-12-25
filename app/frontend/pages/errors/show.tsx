import { Head } from '@inertiajs/react'
import { useState } from 'react'

import PositionBoard from '~/components/position/PositionBoard'
import SolutionControls from '~/components/position/SolutionControls'
import { useSolution } from '~/hooks/useSolution'
import { sideToMove } from '~/lib/fen'
import { useTranslation } from '~/lib/i18n'
import { primaryButton, secondaryButton } from '~/lib/studio'
import type { Position } from '~/types/position'

type Puzzle = Pick<Position, 'fen' | 'solution' | 'description'> & Partial<Pick<Position, 'id' | 'ordinal_number'>>

const samplePositions: Puzzle[] = [
  { fen: '6k1/5ppp/8/8/8/8/5PPP/R5K1 w - - 0 1', solution: 'Ra8#', description: 'Back rank mate' },
  { fen: 'r3k3/8/8/1N6/8/8/8/4K3 w - - 0 1', solution: 'Nc7+ Kd8 Nxa8', description: 'Royal fork' },
  { fen: '6rk/6pp/8/6N1/8/8/8/6K1 w - - 0 1', solution: 'Nf7#', description: 'Smothered mate' },
]

export default function ErrorPage({ status, positions = [], retryable }: {
  status: 404 | 500
  positions?: Puzzle[]
  retryable?: boolean
}) {
  const notFound = status === 404
  const subtitle = notFound ? 'Square not found' : 'Internal server error'

  return (
    <div className="grid min-h-screen place-items-center bg-studio-panel p-4 text-studio-ink antialiased sm:p-6">
      <Head title={`${status} ${notFound ? 'Page not found' : subtitle} — Chesslava`} />
      <main className="flex w-full max-w-4xl flex-col gap-6">
        <header>
          <a href="/positions" className="inline-flex items-center gap-2">
            <span aria-hidden="true" className="grid size-9 place-items-center rounded-lg bg-studio-primary text-xl text-white">♞</span>
            <span>
              <span className="block text-sm leading-tight font-bold">Chesslava</span>
              <span className="block text-xs text-studio-muted">Internal Puzzle Studio</span>
            </span>
          </a>
        </header>
        <section aria-labelledby="error-title" className="grid items-center gap-6 rounded-xl border border-studio-border bg-white p-4 sm:p-6 md:grid-cols-2">
          <div className="flex flex-col gap-4">
            <div className="flex items-center gap-2">
              <span className={`rounded-full bg-studio-accent px-3 py-0.5 font-mono text-xs ${notFound ? 'text-studio-primary' : 'text-[#ba1a1a]'}`}>ERROR {status}</span>
              <span className="text-xs text-studio-muted">{subtitle}</span>
            </div>
            <div className="space-y-2">
              <h1 id="error-title" className="text-2xl font-bold tracking-tight">
                {notFound ? 'This page stepped off the board.' : 'Pieces got knocked over.'}
              </h1>
              <p className="text-sm text-studio-muted">
                {notFound
                  ? `The puzzle, list, or route you are looking for does not exist or may have been moved. ${positions.length ? 'While you are here, here is a random position from the archive.' : 'While you are here, try a sample puzzle.'}`
                  : 'Something unexpected happened on our server while loading this request. Try refreshing in a moment, or enjoy a random puzzle while we reset the board.'}
              </p>
            </div>
            <div className="flex flex-wrap gap-2">
              {!notFound && retryable
                ? <button type="button" className={primaryButton} onClick={() => window.location.reload()}>Try again</button>
                : <a className={primaryButton} href="/positions">Back to Puzzle Library</a>}
              <a className={secondaryButton} href={notFound ? '/lists' : '/accounts/sign_in'}>{notFound ? 'My Lists' : 'Sign in'}</a>
            </div>
          </div>
          <RandomPosition positions={positions.length > 1 ? positions : [...positions, ...samplePositions]} />
        </section>
      </main>
    </div>
  )
}

function RandomPosition({ positions }: { positions: Puzzle[] }) {
  const [index, setIndex] = useState(0)
  const currentIndex = index % positions.length
  const position = positions[currentIndex]
  const newPosition = () => setIndex((currentIndex + 1 + Math.floor(Math.random() * (positions.length - 1))) % positions.length)

  return (
    <aside aria-label="Random chess position" className="flex min-w-0 flex-col gap-2 rounded-xl border border-studio-border bg-studio-panel p-3">
      <div className="flex flex-wrap items-center justify-between gap-2">
        <span aria-live="polite" className="text-xs text-studio-muted">
          {position.ordinal_number !== undefined
            ? <span className="font-mono font-semibold text-studio-primary">#{position.ordinal_number} · </span>
            : <span className="font-semibold text-studio-primary">Sample puzzle · </span>}
          {position.description}
        </span>
        <button type="button" className="rounded-full border border-studio-border bg-white px-2 py-1 text-xs font-medium hover:bg-studio-accent" onClick={newPosition}>
          <span aria-hidden="true">↻ </span>New position
        </button>
      </div>
      <PuzzlePreview key={position.id ?? position.fen} position={position} />
    </aside>
  )
}

function PuzzlePreview({ position }: { position: Puzzle }) {
  const solution = useSolution(position.fen, position.solution)
  const { t } = useTranslation()

  return (
    <>
      <PositionBoard fen={solution.fen} lastMove={solution.lastMove} compact />
      <div className="flex flex-wrap items-center justify-between gap-2">
        <span className="text-xs text-studio-muted">{t(sideToMove(solution.fen) === 'White' ? 'positionWhiteToMove' : 'positionBlackToMove')}</span>
        <SolutionControls solution={solution} compact />
        {position.id && position.ordinal_number !== undefined && <a className="text-xs font-semibold text-studio-primary hover:underline" href={`/positions/${position.ordinal_number}`}>Solve position</a>}
      </div>
    </>
  )
}
