import type { Position } from '~/types/position'

type Props = { position: Position }

const rows = (position: Position): [string, string | number | null][] => [
  ['White', position.player_white],
  ['Black', position.player_black],
  ['Place', position.place],
  ['Year', position.year],
  ['Source', position.source],
]

export default function PositionMetadata({ position }: Props) {
  const present = rows(position).filter(([, value]) => value !== null && value !== '')

  return (
    <section>
      <h1>Position #{position.ordinal_number}</h1>
      {position.description && <p>{position.description}</p>}
      <dl>
        {present.map(([label, value]) => (
          <div key={label}>
            <dt>{label}</dt>
            <dd>{value}</dd>
          </div>
        ))}
      </dl>
    </section>
  )
}
