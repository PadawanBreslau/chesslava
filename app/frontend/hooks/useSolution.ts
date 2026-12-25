import { useMemo, useState } from 'react'

import { parseSolution, solutionFrames } from '~/lib/solution'

export function useSolution(fen: string, solution: string | null) {
  const moves = useMemo(() => parseSolution(solution), [solution])
  const frames = useMemo(() => solutionFrames(fen, moves), [fen, moves])
  const [requestedStep, setStep] = useState(0)

  const lastStep = frames.length - 1
  const step = Math.min(requestedStep, lastStep)

  return {
    ...frames[step],
    step,
    moves: moves.slice(0, lastStep),
    firstMove: frames[1]?.san,
    hasSolution: lastStep > 0,
    lastStep,
    uciMoves: frames.slice(1, step + 1).map((frame) => frame.uciMove).join(' '),
    goTo: (index: number) => setStep(Math.max(0, index)),
    start: () => setStep(0),
    previous: () => setStep((current) => Math.max(Math.min(current, lastStep) - 1, 0)),
    next: () => setStep((current) => Math.min(current + 1, lastStep)),
    end: () => setStep(lastStep),
  }
}
