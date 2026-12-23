import { Head, Link, usePage } from '@inertiajs/react'

import { PositionsLayout } from '~/components/PositionsLayout'
import ConfirmationDialog from '~/components/ConfirmationDialog'
import AddToLists from '~/components/lists/AddToLists'
import ListSelector from '~/components/lists/ListSelector'
import EngineAnalysis from '~/components/position/EngineAnalysis'
import PositionBoard from '~/components/position/PositionBoard'
import PositionMetadata from '~/components/position/PositionMetadata'
import SolutionControls from '~/components/position/SolutionControls'
import { useSolution } from '~/hooks/useSolution'
import { usePlaybackKeys } from '~/hooks/usePlaybackKeys'
import { useListMembership } from '~/hooks/useListMembership'
import type { StudioPreferences } from '~/lib/boardThemes'
import { sideToMove } from '~/lib/fen'
import { useTranslation } from '~/lib/i18n'
import { figurineMove, localizedMove } from '~/lib/solution'
import { addedButton, primaryButton, secondaryButton, studioUrl } from '~/lib/studio'
import type { Position } from '~/types/position'
import type { ListSummary, MembershipProps } from '~/types/positionList'

type Props = { position: Position; engines: string[] } & MembershipProps

export default function Show(props: Props) {
  return <PositionView key={props.position.id} {...props} />
}

function PositionView({ position, engines, targetListId, memberIds }: Props) {
  const { t, locale } = useTranslation()
  const solution = useSolution(position.fen, position.solution)
  const { signedIn, lists, studioPreferences } = usePage<{ signedIn: boolean; lists: ListSummary[] } & StudioPreferences>().props
  const { setMembership, processing, pending, cancelRemoval, confirmRemoval } = useListMembership(targetListId)
  const added = memberIds.includes(position.id)
  const targetSelection = lists.length ? targetListId ?? '' : undefined
  const [, turn, , , , fullmove] = position.fen.split(' ')
  const initialPly = turn === 'b' ? 1 : 0
  usePlaybackKeys(solution.previous, solution.next, solution.hasSolution && !pending)

  return (
    <PositionsLayout targetListId={targetSelection}>
      <Head title={`Position #${position.ordinal_number}`} />
      <header className="sticky top-0 z-20 flex flex-wrap items-center justify-between gap-3 border-b border-studio-border bg-white px-6 py-3">
        <div className="flex items-center gap-3">
          <h1 className="font-mono text-lg font-bold tabular-nums">#{position.ordinal_number}</h1>
          <span className="rounded-full bg-studio-accent px-3 py-1 text-xs font-medium text-studio-muted">
            {t(sideToMove(solution.fen) === 'White' ? 'positionWhiteToMove' : 'positionBlackToMove')}
          </span>
        </div>
        {targetSelection !== undefined ? (
          <div className="flex min-w-0 flex-wrap items-center gap-2">
            <ListSelector
              label={t('positionLibraryTargetList')}
              listId={targetSelection}
              urlFor={(id) => studioUrl(`/positions/${position.id}`, 1, id)}
              disabled={processing}
              allowEmpty
            />
            {targetListId ? (
              <>
                <Link href={`/lists/${targetListId}`} className={secondaryButton}>{t('positionLibraryViewList')}</Link>
                <button type="button" className={added ? addedButton : primaryButton} disabled={processing} onClick={() => setMembership(position.id, !added, position.ordinal_number)}>
                  {t(added ? 'positionLibraryRemoveFromList' : 'positionLibraryAddToList')}
                </button>
              </>
            ) : <AddToLists key={position.id} position={position} />}
          </div>
        ) : signedIn && <p className="text-sm text-studio-muted">{t('positionCreateList')}</p>}
      </header>
      <main className="p-6 lg:p-8">
        <div className="grid grid-cols-1 items-start gap-6 xl:grid-cols-2">
          <section aria-label={t('positionBoardAndControls')} className="flex flex-col gap-4">
            <PositionBoard fen={solution.fen} lastMove={solution.lastMove} />
            <SolutionControls solution={solution} />
          </section>
          <section aria-label={t('positionInformationAndMoves')} className="flex flex-col gap-5">
            <PositionMetadata position={position} />
            {solution.hasSolution && (
              <section className="flex flex-col gap-3 rounded-xl border border-studio-border bg-white p-5">
                <h2 className="text-base font-semibold">{t('positionMoves')}</h2>
                <ol className="flex flex-wrap gap-2 rounded-lg border border-studio-border bg-studio-panel p-3 font-mono text-sm">
                  {solution.moves.map((move, index) => {
                    const ply = initialPly + index
                    const number = Number(fullmove) + Math.floor(ply / 2)
                    const prefix = ply % 2 === 0 ? `${number}. ` : index === 0 ? `${number}... ` : ''
                    const active = index + 1 === solution.step
                    return (
                      <li key={`${index}-${move}`}>
                        <button
                          type="button"
                          aria-current={active ? 'step' : undefined}
                          className={`rounded px-1.5 py-0.5 ${active ? 'bg-studio-primary font-semibold text-white' : 'hover:bg-studio-accent'}`}
                          onClick={() => solution.goTo(index + 1)}
                        >
                          {prefix}{studioPreferences?.notation === 'figurine' ? figurineMove(move) : localizedMove(move, locale)}
                        </button>
                      </li>
                    )
                  })}
                </ol>
              </section>
            )}
            <EngineAnalysis positionId={position.id} fen={solution.fen} moves={solution.uciMoves}
              engines={engines} figurines={studioPreferences?.notation === 'figurine'} />
            <section className="flex flex-col gap-2 rounded-xl border border-studio-border bg-white p-4">
              <h2 className="text-xs font-semibold tracking-wider text-studio-muted uppercase">{t('positionFen')}</h2>
              <code className="break-all font-mono text-xs text-studio-muted">{position.fen}</code>
            </section>
          </section>
        </div>
      </main>
      <ConfirmationDialog open={!!pending} title={t('uiRemoveDialogTitle')} description={pending ? t('uiRemoveDialogDescription', pending) : ''} processing={processing} onCancel={cancelRemoval} onConfirm={confirmRemoval} />
    </PositionsLayout>
  )
}
