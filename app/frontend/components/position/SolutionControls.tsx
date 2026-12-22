import type { useSolution } from '~/hooks/useSolution'

type Props = { solution: ReturnType<typeof useSolution> }

export default function SolutionControls({ solution }: Props) {
  if (!solution.hasSolution) {
    return <p className="rounded-xl border border-studio-border bg-white p-4 text-sm text-studio-muted">No solution available.</p>
  }

  return (
    <section className="flex flex-wrap items-center justify-between gap-3 rounded-xl border border-studio-border bg-white p-3">
      <div role="group" aria-label="Move playback controls" className="flex items-center gap-2">
        <button type="button" aria-label="Start position" onClick={solution.start} disabled={solution.step === 0} className="grid size-9 place-items-center rounded-full border border-studio-border text-sm hover:bg-studio-panel disabled:opacity-40">|◀</button>
        <button type="button" aria-label="Previous move" onClick={solution.previous} disabled={solution.step === 0} className="grid size-9 place-items-center rounded-full border border-studio-border text-sm hover:bg-studio-panel disabled:opacity-40">‹</button>
        <span className="min-w-20 text-center font-mono text-xs text-studio-muted tabular-nums">{solution.step}/{solution.lastStep}</span>
        <button type="button" aria-label="Next move" onClick={solution.next} disabled={solution.step === solution.lastStep} className="grid size-9 place-items-center rounded-full border border-studio-border text-sm hover:bg-studio-panel disabled:opacity-40">›</button>
        <button type="button" aria-label="Final move" onClick={solution.end} disabled={solution.step === solution.lastStep} className="grid size-9 place-items-center rounded-full border border-studio-border text-sm hover:bg-studio-panel disabled:opacity-40">▶|</button>
      </div>
    </section>
  )
}
