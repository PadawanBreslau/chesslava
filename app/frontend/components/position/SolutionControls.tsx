import type { useSolution } from '~/hooks/useSolution'
import { useTranslation } from '~/lib/i18n'

type Props = { solution: ReturnType<typeof useSolution>; compact?: boolean }

function PlaybackButton({ label, onClick, disabled, forward = false, skip = false }: {
  label: string
  onClick: () => void
  disabled: boolean
  forward?: boolean
  skip?: boolean
}) {
  return (
    <button
      type="button"
      aria-label={label}
      title={label}
      onClick={onClick}
      disabled={disabled}
      className="grid size-8 shrink-0 place-items-center rounded-full border border-studio-border bg-white text-studio-primary transition-colors duration-100 ease-out enabled:hover:border-studio-primary enabled:hover:bg-studio-accent focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-studio-primary disabled:bg-studio-panel disabled:text-studio-muted/55"
    >
      <svg aria-hidden="true" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" className={`size-[18px] ${forward ? 'rotate-180' : ''}`}>
        <path d={skip ? 'M15 7l-5 5 5 5M6 7v10' : 'm14 7-5 5 5 5'} />
      </svg>
    </button>
  )
}

export default function SolutionControls({ solution, compact = false }: Props) {
  const { t } = useTranslation()

  if (!compact && !solution.hasSolution) {
    return <p className="rounded-xl border border-studio-border bg-white p-4 text-sm text-studio-muted">{t('positionNoSolution')}</p>
  }

  const controls = (
    <div role="group" aria-label={t('positionPlaybackControls')} className={`flex items-center ${compact ? 'gap-1' : 'gap-2'}`}>
      <PlaybackButton label={t('positionPlaybackStart')} onClick={solution.start} disabled={solution.step === 0} skip />
      <PlaybackButton label={t('positionPlaybackPrevious')} onClick={solution.previous} disabled={solution.step === 0} />
      {!compact && <span className="min-w-20 text-center font-mono text-xs text-studio-muted tabular-nums">{t('positionPlaybackProgress', { step: solution.step, total: solution.lastStep })}</span>}
      <PlaybackButton label={t('positionPlaybackNext')} onClick={solution.next} disabled={solution.step === solution.lastStep} forward />
      <PlaybackButton label={t('positionPlaybackEnd')} onClick={solution.end} disabled={solution.step === solution.lastStep} forward skip />
    </div>
  )

  if (compact) return controls

  return (
    <section className="flex flex-wrap items-center justify-between gap-3 rounded-xl border border-studio-border bg-white p-3">
      {controls}
    </section>
  )
}
