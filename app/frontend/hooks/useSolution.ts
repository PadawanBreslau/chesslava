import { useMemo, useState } from 'react'

import { parseSolution, solutionFens } from '~/lib/solution'

export function useSolution(fen: string, solution: string | null) {
  const moves = useMemo(() => parseSolution(solution), [solution])
  const fens = useMemo(() => solutionFens(fen, moves), [fen, moves])
  const [step, setStep] = useState(0)

  const playedMoves = fens.length - 1

  return {
    fen: fens[step],
    step,
    moves: moves.slice(0, playedMoves),
    hasSolution: playedMoves > 0,
    canStepForward: step < playedMoves,
    next: () => setStep((current) => Math.min(current + 1, playedMoves)),
    reset: () => setStep(0),
    showAll: () => setStep(playedMoves),
  }
}
