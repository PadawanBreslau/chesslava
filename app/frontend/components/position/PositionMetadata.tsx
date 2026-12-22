import { useTranslation } from '~/lib/i18n'
import type { Position } from '~/types/position'

type Props = { position: Position }

const rows = (position: Position) => [
  ['positionMetadataWhite', position.player_white],
  ['positionMetadataBlack', position.player_black],
  ['positionMetadataPlace', position.place],
  ['positionMetadataYear', position.year],
  ['positionMetadataSource', position.source],
] as const

export default function PositionMetadata({ position }: Props) {
  const { t } = useTranslation()
  const present = rows(position).filter(([, value]) => value !== null && value !== '')

  return (
    <section className="flex flex-col gap-4 rounded-xl border border-studio-border bg-white p-5">
      <h2 className="text-base font-semibold">{t('positionMetadataTitle')}</h2>
      {position.description && <p className="border-t border-studio-border pt-3 text-sm leading-relaxed text-studio-muted">{position.description}</p>}
      <dl className="grid grid-cols-1 gap-4 border-t border-studio-border pt-4 sm:grid-cols-2">
        {present.map(([label, value]) => (
          <div key={label} className="flex flex-col gap-1">
            <dt className="text-xs font-medium tracking-wider text-studio-muted uppercase">{t(label)}</dt>
            <dd className="text-sm">{value}</dd>
          </div>
        ))}
      </dl>
    </section>
  )
}
