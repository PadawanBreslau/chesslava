import type { useSolution } from '~/hooks/useSolution'
import { useTranslation } from '~/lib/i18n'
import { figurineMove, localizedMove } from '~/lib/solution'

type Props = {
  solution: ReturnType<typeof useSolution>
  notation?: 'figurine' | string
}

export default function SolutionMoves({ solution, notation }: Props) {
  const { locale } = useTranslation()

  if (!solution.hasSolution) return null

  return (
    <ol className="flex flex-wrap gap-2 rounded-lg border border-studio-border bg-studio-panel p-3 font-mono text-sm">
      {solution.moves.map((move, index) => (
        <li
          key={`${index}-${move}`}
          aria-current={index + 1 === solution.step ? 'step' : undefined}
          className={`rounded px-1.5 py-0.5 ${index + 1 === solution.step ? 'bg-studio-primary font-semibold text-white' : ''}`}
        >
          {notation === 'figurine' ? figurineMove(move) : localizedMove(move, locale)}
        </li>
      ))}
    </ol>
  )
}
