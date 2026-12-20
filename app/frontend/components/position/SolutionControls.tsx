import type { useSolution } from '~/hooks/useSolution'

type Props = { solution: ReturnType<typeof useSolution> }

export default function SolutionControls({ solution }: Props) {
  if (!solution.hasSolution) return <p>No solution available.</p>

  return (
    <section>
      <h2>Solution</h2>
      <ol>
        {solution.moves.map((move, index) => (
          <li key={index} aria-current={index + 1 === solution.step ? 'step' : undefined}>
            {move}
          </li>
        ))}
      </ol>
      <button type="button" onClick={solution.start} disabled={solution.step === 0}>
        Start
      </button>{' '}
      <button type="button" onClick={solution.previous} disabled={solution.step === 0}>
        Previous
      </button>{' '}
      <button type="button" onClick={solution.next} disabled={solution.step === solution.lastStep}>
        Next
      </button>{' '}
      <button type="button" onClick={solution.end} disabled={solution.step === solution.lastStep}>
        End
      </button>
    </section>
  )
}
