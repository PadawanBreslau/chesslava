import { useMemo, useState } from 'react'

import { parseSolution, solutionFens, solutionHighlights } from '~/lib/solution'

export function useSolution(fen: string, solution: string | null) {
  const moves = useMemo(() => parseSolution(solution), [solution])
  const fens = useMemo(() => solutionFens(fen, moves), [fen, moves])
  const [step, setStep] = useState(0)

  const lastStep = fens.length - 1

  return {
    fen: fens[step],
    highlights: solutionHighlights(fen, moves, step),
    step,
    moves: moves.slice(0, lastStep),
    hasSolution: lastStep > 0,
    lastStep,
    start: () => setStep(0),
    previous: () => setStep((current) => Math.max(current - 1, 0)),
    next: () => setStep((current) => Math.min(current + 1, lastStep)),
    end: () => setStep(lastStep),
  }
}
