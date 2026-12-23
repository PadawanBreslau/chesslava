import { useEffect, useState } from 'react'

import EngineEvaluation, { type Evaluation } from '~/components/position/EngineEvaluation'
import MoveNotation from '~/components/position/MoveNotation'
import { useTranslation } from '~/lib/i18n'
import { solutionFrames } from '~/lib/solution'
import { secondaryButton } from '~/lib/studio'

type Props = {
  positionId: string
  fen: string
  moves: string
  engines: string[]
  figurines: boolean
  activeVariation?: number
  step: number
  onSelect: (index: number, moves: string, step: number) => void
  onReset: () => void
}

export default function EngineAnalysis({ engines, onReset, ...position }: Props) {
  const { t } = useTranslation()
  const [enabled, setEnabled] = useState(false)
  const [selection, setSelection] = useState('')
  const engine = engines.includes(selection) ? selection : engines[0]

  return (
    <section className="flex flex-col gap-3 rounded-xl border border-studio-border bg-white p-5">
      <h2 className="text-base font-semibold">{t('positionEngineAnalysis')}</h2>
      <div className="flex flex-wrap items-center gap-3">
        <button type="button" className={secondaryButton} aria-pressed={enabled} disabled={!engine}
          onClick={() => { onReset(); setEnabled(!enabled) }}>
          {t('positionEngineToggle')}
        </button>
        {enabled && engine && (
          <label className="flex items-center gap-2 text-sm">
            {t('positionEngine')}
            <select className="rounded-md border-studio-border text-sm" value={engine}
              onChange={(event) => { onReset(); setSelection(event.target.value) }}>
              {engines.map((name) => <option key={name}>{name}</option>)}
            </select>
          </label>
        )}
      </div>
      {!engine && <p className="text-sm text-studio-muted">{t('positionEngineUnavailable')}</p>}
      {enabled && engine && <EngineLines key={`${engine}:${position.fen}:${position.moves}`} engine={engine} {...position} />}
    </section>
  )
}

function EngineLines({ engine, positionId, fen, moves, figurines, activeVariation, step, onSelect }: Omit<Props, 'engines' | 'onReset'> & { engine: string }) {
  const { t } = useTranslation()
  const [analysis, setAnalysis] = useState<{ lines: string[]; evaluations?: Evaluation[] } | null>(null)
  const [failed, setFailed] = useState(false)

  useEffect(() => {
    const controller = new AbortController()
    let timer: ReturnType<typeof setTimeout>

    async function analyze(retry = true) {
      try {
        const response = await fetch(`/positions/${encodeURIComponent(positionId)}/analysis`, {
          method: 'POST',
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
            'X-CSRF-Token': document.querySelector<HTMLMetaElement>('meta[name="csrf-token"]')?.content ?? '',
          },
          body: JSON.stringify({ engine, moves }),
          signal: controller.signal,
        })
        if (controller.signal.aborted) return
        if (response.status === 409 && retry) {
          timer = setTimeout(() => void analyze(false), 750)
          return
        }
        if (!response.ok) throw new Error('Analysis unavailable')
        const data = await response.json() as { lines: string[]; evaluations?: Evaluation[] }
        if (!controller.signal.aborted) setAnalysis(data)
      } catch {
        if (!controller.signal.aborted) setFailed(true)
      }
    }

    timer = setTimeout(() => void analyze(), 250)
    return () => {
      clearTimeout(timer)
      controller.abort()
    }
  }, [engine, positionId, moves])

  const variations = analysis?.lines.map((line, index) => ({
    line,
    index,
    moves: solutionFrames(fen, line.split(' ')).flatMap(({ san }) => san ? [san] : []),
  })).filter(({ moves }) => moves.length > 0)

  return (
    <div role="status" className="text-sm text-studio-muted">
      {failed ? t('positionEngineFailed') : !variations ? t('positionEngineLoading') : variations.length ? (
        <ol className="space-y-3">
          {variations.map(({ line, index, moves }) => (
            <li key={`${index}-${line}`} className="flex flex-wrap items-center gap-1">
              <MoveNotation compact fen={fen} moves={moves} step={activeVariation === index ? step : undefined} figurines={figurines}
                onSelect={(step) => onSelect(index, line, step)} />
              <EngineEvaluation fen={fen} evaluation={analysis?.evaluations?.[index]} />
            </li>
          ))}
        </ol>
      ) : t('positionEngineNoMoves')}
    </div>
  )
}
