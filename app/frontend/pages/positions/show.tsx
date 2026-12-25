import { Head, Link, usePage } from '@inertiajs/react'
import { useState } from 'react'

import { PositionsLayout } from '~/components/PositionsLayout'
import ConfirmationDialog from '~/components/ConfirmationDialog'
import AddToLists from '~/components/lists/AddToLists'
import ListSelector from '~/components/lists/ListSelector'
import EngineAnalysis from '~/components/position/EngineAnalysis'
import MoveNotation from '~/components/position/MoveNotation'
import PositionBoard from '~/components/position/PositionBoard'
import PositionMetadata from '~/components/position/PositionMetadata'
import PositionVoting from '~/components/position/PositionVoting'
import SolutionControls from '~/components/position/SolutionControls'
import TurnIndicator from '~/components/position/TurnIndicator'
import { useSolution } from '~/hooks/useSolution'
import { usePlaybackKeys } from '~/hooks/usePlaybackKeys'
import { useListMembership } from '~/hooks/useListMembership'
import type { StudioPreferences } from '~/lib/boardThemes'
import { sideToMove } from '~/lib/fen'
import { useTranslation } from '~/lib/i18n'
import { addedButton, primaryButton, secondaryButton, studioUrl } from '~/lib/studio'
import type { Position } from '~/types/position'
import type { ListSummary, MembershipProps } from '~/types/positionList'

type Props = { position: Position; engines: string[]; userVote: { id: string; stars: number } | null } & MembershipProps

export default function Show(props: Props) {
  return <PositionView key={props.position.id} {...props} />
}

function PositionView({ position, engines, userVote, targetListId, memberIds }: Props) {
  const { locale, t } = useTranslation()
  const solution = useSolution(position.fen, position.solution)
  const [variation, setVariation] = useState<{ index: number; moves: string } | null>(null)
  const variationSolution = useSolution(solution.fen, variation?.moves ?? null)
  const playback = variation ? variationSolution : solution
  const { signedIn, lists, studioPreferences } = usePage<{ signedIn: boolean; lists: ListSummary[] } & StudioPreferences>().props
  const { setMembership, processing, pending, cancelRemoval, confirmRemoval } = useListMembership(targetListId)
  const added = memberIds.includes(position.id)
  const targetSelection = lists.length ? targetListId ?? '' : undefined
  usePlaybackKeys(playback.previous, playback.next, playback.hasSolution && !pending)

  return (
    <PositionsLayout targetListId={targetSelection}>
      <Head title={`Position #${position.ordinal_number}`} />
      <header className="sticky top-0 z-20 flex flex-wrap items-center justify-between gap-3 border-b border-studio-border bg-white px-6 py-3">
        <div className="flex items-center gap-3">
          <h1 className="font-mono text-lg font-bold tabular-nums">#{position.ordinal_number}</h1>
          <TurnIndicator side={sideToMove(playback.fen)} />
          <AverageRating position={position} locale={locale} label={t('positionAverageRatingLabel')} />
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
            <PositionBoard fen={playback.fen} lastMove={playback.lastMove} />
            <SolutionControls solution={playback} />
          </section>
          <section aria-label={t('positionInformationAndMoves')} className="flex flex-col gap-5">
            {solution.hasSolution && (
              <section className="flex flex-col gap-3 rounded-xl border border-studio-border bg-white p-5">
                <h2 className="text-base font-semibold">{t('positionMoves')}</h2>
                <MoveNotation fen={position.fen} moves={solution.moves} step={variation ? undefined : solution.step}
                  figurines={studioPreferences?.notation === 'figurine'}
                  onSelect={(step) => { setVariation(null); solution.goTo(step) }} />
              </section>
            )}
            <EngineAnalysis positionId={position.id} fen={solution.fen} moves={solution.uciMoves}
              engines={engines} figurines={studioPreferences?.notation === 'figurine'}
              activeVariation={variation?.index} step={variationSolution.step}
              onSelect={(index, moves, step) => { setVariation({ index, moves }); variationSolution.goTo(step) }}
              onReset={() => setVariation(null)} />
            <section className="flex flex-col gap-2 rounded-xl border border-studio-border bg-white p-4">
              <h2 className="text-xs font-semibold tracking-wider text-studio-muted uppercase">{t('positionFen')}</h2>
              <code className="break-all font-mono text-xs text-studio-muted">{position.fen}</code>
            </section>
            <PositionVoting position={position} userVote={userVote} signedIn={signedIn} />
            <PositionMetadata position={position} />
          </section>
        </div>
      </main>
      <ConfirmationDialog open={!!pending} title={t('uiRemoveDialogTitle')} description={pending ? t('uiRemoveDialogDescription', pending) : ''} processing={processing} onCancel={cancelRemoval} onConfirm={confirmRemoval} />
    </PositionsLayout>
  )
}

function AverageRating({ position, locale, label }: { position: Position; locale: string; label: string }) {
  const votes = position.votes ?? []
  if (!votes.length) return null

  const average = position.average_vote ?? votes.reduce((sum, vote) => sum + vote.stars, 0) / votes.length

  return (
    <span aria-label={`${label}: ${average.toFixed(1)} / 5`} className="inline-flex items-center gap-1 text-sm font-semibold text-amber-600">
      <span aria-hidden="true" className="relative inline-block tracking-tight">
        <span className="text-studio-border">★★★★★</span>
        <span className="absolute inset-y-0 left-0 overflow-hidden whitespace-nowrap" style={{ width: `${average / 5 * 100}%` }}>★★★★★</span>
      </span>
      <span>{new Intl.NumberFormat(locale, { minimumFractionDigits: 1, maximumFractionDigits: 1 }).format(average)}</span>
    </span>
  )
}
