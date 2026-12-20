import type { useSolution } from '~/hooks/useSolution'

type Props = { solution: ReturnType<typeof useSolution> }

export default function SolutionControls({ solution }: Props) {
  if (!solution.hasSolution) return <p>No solution available.</p>

  return (
    <section>
      <h2>Solution</h2>
      <p>{solution.moves.map((move, index) => (index < solution.step ? move : '…')).join(' ')}</p>
      <button type="button" onClick={solution.next} disabled={!solution.canStepForward}>
        Next move
      </button>{' '}
      <button type="button" onClick={solution.showAll} disabled={!solution.canStepForward}>
        Show solution
      </button>{' '}
      <button type="button" onClick={solution.reset} disabled={solution.step === 0}>
        Reset
      </button>
    </section>
  )
}
