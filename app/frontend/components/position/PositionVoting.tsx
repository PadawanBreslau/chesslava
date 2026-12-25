import { Link } from '@inertiajs/react'
import { useState } from 'react'

import { useTranslation } from '~/lib/i18n'
import type { Position } from '~/types/position'

type Vote = { id: string; stars: number }

export default function PositionVoting({ position, userVote, signedIn }: {
  position: Position
  userVote: Vote | null
  signedIn: boolean
}) {
  const { locale, t } = useTranslation()
  const [votes, setVotes] = useState<Vote[]>(position.votes ?? [])
  const [mine, setMine] = useState(userVote)
  const [processing, setProcessing] = useState(false)
  const [failed, setFailed] = useState(false)
  const average = votes.length ? votes.reduce((sum, vote) => sum + vote.stars, 0) / votes.length : null

  async function rate(stars: number) {
    if (processing) return
    setProcessing(true)
    setFailed(false)
    try {
      const response = await fetch(`/api/v1/positions/${encodeURIComponent(position.id)}/votes`, {
        method: 'POST',
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'X-CSRF-Token': document.querySelector<HTMLMetaElement>('meta[name="csrf-token"]')?.content ?? '',
        },
        body: JSON.stringify({ stars }),
      })
      if (!response.ok) throw new Error('Vote unavailable')
      const vote = await response.json() as Vote
      setVotes((current) => [...current.filter((item) => item.id !== vote.id), vote])
      setMine(vote)
    } catch {
      setFailed(true)
    } finally {
      setProcessing(false)
    }
  }

  return (
    <section className="flex flex-col gap-3 rounded-xl border border-studio-border bg-white p-5">
      <h2 className="text-base font-semibold">{t('positionRating')}</h2>
      <p className="text-sm text-studio-muted">
        {average === null ? t('positionUnrated') : t('positionAverageRating', {
          rating: new Intl.NumberFormat(locale, { minimumFractionDigits: 1, maximumFractionDigits: 1 }).format(average),
          count: votes.length,
        })}
      </p>
      {signedIn ? (
        <div>
          <p className="mb-2 text-sm font-medium">{t('positionYourRating')}</p>
          <div role="group" aria-label={t('positionYourRating')} className="flex gap-1">
            {[1, 2, 3, 4, 5].map((stars) => (
              <button key={stars} type="button" disabled={processing} onClick={() => void rate(stars)}
                aria-label={t(stars === 1 ? 'positionRateOneStar' : 'positionRateStars', { count: stars })} aria-pressed={mine?.stars === stars}
                className={`rounded px-1 text-2xl hover:text-amber-500 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-studio-primary disabled:opacity-50 ${stars <= (mine?.stars ?? 0) ? 'text-amber-500' : 'text-studio-muted'}`}>
                <span aria-hidden="true">★</span>
              </button>
            ))}
          </div>
          {failed && <p role="alert" className="mt-2 text-sm text-red-700">{t('positionVoteFailed')}</p>}
        </div>
      ) : <p className="text-sm text-studio-muted"><Link href="/accounts/sign_in" className="text-studio-primary underline">{t('positionSignInToVote')}</Link></p>}
    </section>
  )
}
