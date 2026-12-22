import type { useSolution } from '~/hooks/useSolution'
import { useTranslation } from '~/lib/i18n'

type Props = { solution: ReturnType<typeof useSolution>; compact?: boolean }

export default function SolutionControls({ solution, compact = false }: Props) {
  const { t } = useTranslation()

  if (!solution.hasSolution) {
    return <p className="rounded-xl border border-studio-border bg-white p-4 text-sm text-studio-muted">{t('positionNoSolution')}</p>
  }

  return (
    <section className={compact ? 'flex items-center gap-0.5' : 'flex flex-wrap items-center justify-between gap-3 rounded-xl border border-studio-border bg-white p-3'}>
      <div role="group" aria-label={t('positionPlaybackControls')} className="flex items-center gap-2">
        <button type="button" aria-label={t('positionPlaybackStart')} onClick={solution.start} disabled={solution.step === 0} className="grid size-9 place-items-center rounded-full border border-studio-border text-sm hover:bg-studio-panel disabled:opacity-40">|◀</button>
        <button type="button" aria-label={t('positionPlaybackPrevious')} onClick={solution.previous} disabled={solution.step === 0} className="grid size-9 place-items-center rounded-full border border-studio-border text-sm hover:bg-studio-panel disabled:opacity-40">‹</button>
        <span className="min-w-20 text-center font-mono text-xs text-studio-muted tabular-nums">{t('positionPlaybackProgress', { step: solution.step, total: solution.lastStep })}</span>
        <button type="button" aria-label={t('positionPlaybackNext')} onClick={solution.next} disabled={solution.step === solution.lastStep} className="grid size-9 place-items-center rounded-full border border-studio-border text-sm hover:bg-studio-panel disabled:opacity-40">›</button>
        <button type="button" aria-label={t('positionPlaybackEnd')} onClick={solution.end} disabled={solution.step === solution.lastStep} className="grid size-9 place-items-center rounded-full border border-studio-border text-sm hover:bg-studio-panel disabled:opacity-40">▶|</button>
      </div>
    </section>
  )
}
