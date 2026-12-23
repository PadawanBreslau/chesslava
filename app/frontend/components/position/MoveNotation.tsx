import { useTranslation } from '~/lib/i18n'
import { figurineMove, localizedMove } from '~/lib/solution'

type Props = {
  fen: string
  moves: string[]
  step?: number
  figurines: boolean
  onSelect: (step: number) => void
  compact?: boolean
}

export default function MoveNotation({ fen, moves, step, figurines, onSelect, compact = false }: Props) {
  const { locale } = useTranslation()
  const [, turn, , , , fullmove] = fen.split(' ')
  const initialPly = turn === 'b' ? 1 : 0

  return (
    <ol className={`flex flex-wrap ${compact ? 'gap-0.5 p-1' : 'gap-2 rounded-lg border border-studio-border bg-studio-panel p-3'} font-mono text-sm`}>
      {moves.map((move, index) => {
        const ply = initialPly + index
        const number = Number(fullmove) + Math.floor(ply / 2)
        const prefix = ply % 2 === 0 ? `${number}. ` : index === 0 ? `${number}... ` : ''
        const active = index + 1 === step
        return (
          <li key={`${index}-${move}`}>
            <button
              type="button"
              aria-current={active ? 'step' : undefined}
              className={`rounded px-1.5 py-0.5 ${active ? 'bg-studio-primary font-semibold text-white' : 'hover:bg-studio-accent'}`}
              onClick={() => onSelect(index + 1)}
            >
              {prefix}{figurines ? figurineMove(move) : localizedMove(move, locale)}
            </button>
          </li>
        )
      })}
    </ol>
  )
}
