import { useTranslation } from '~/lib/i18n'

type Props = { side: 'White' | 'Black'; compact?: boolean }

export default function TurnIndicator({ side, compact = false }: Props) {
  const { t } = useTranslation()
  const white = side === 'White'

  return (
    <span
      className={`inline-flex items-center gap-1.5 rounded-full border px-3 py-1 font-semibold ${compact ? 'text-sm' : 'text-base'} ${
        white ? 'border-studio-ink bg-white text-studio-ink' : 'border-studio-ink bg-studio-ink text-white'
      }`}
    >
      <span aria-hidden="true" className="text-lg leading-none">{white ? '♙' : '♟'}</span>
      {t(white ? 'positionWhiteToMove' : 'positionBlackToMove')}
    </span>
  )
}
