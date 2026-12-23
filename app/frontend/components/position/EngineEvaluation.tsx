import { useTranslation } from '~/lib/i18n'

export type Evaluation = {
  score?: number
  mate?: number
  score_bound?: 'lowerbound' | 'upperbound'
}

export default function EngineEvaluation({ evaluation, fen }: { evaluation?: Evaluation; fen: string }) {
  const { t } = useTranslation()
  const raw = evaluation?.mate ?? evaluation?.score
  if (raw === undefined || !Number.isFinite(raw)) return null

  const whiteToMove = fen.split(' ')[1] === 'w'
  const score = raw * (whiteToMove ? 1 : -1)
  const value = Object.is(score, -0) ? 0 : score
  const advantage = evaluation?.mate === 0 ? (whiteToMove ? -1 : 1) : value
  const sign = advantage > 0 ? '+' : advantage < 0 ? '−' : ''
  const number = evaluation?.mate !== undefined ? `${sign}M${Math.abs(value)}` : `${sign}${Math.abs(value).toFixed(2)}`
  const lowerBound = evaluation?.score_bound === 'lowerbound'
  const bound = evaluation?.score_bound ? (lowerBound === whiteToMove ? '≥' : '≤') : ''
  const color = advantage > 0 ? 'bg-blue-100 text-blue-900' : advantage < 0 ? 'bg-orange-100 text-orange-900' : 'bg-slate-100 text-slate-900'

  return (
    <span
      title={t('positionEngineEvaluationWhite')}
      aria-label={`${t('positionEngineEvaluationWhite')}: ${bound}${number}`}
      className={`inline-flex shrink-0 items-center rounded-lg px-3 py-1.5 font-mono text-sm font-bold tabular-nums ${color}`}
    >
      {bound}{number}
    </span>
  )
}
