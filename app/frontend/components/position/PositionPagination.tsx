import { Link } from '@inertiajs/react'

import { primaryButton, secondaryButton } from '~/lib/studio'
import type { PositionPage } from '~/types/position'

export default function PositionPagination({ pagination, urlFor }: {
  pagination: PositionPage['pagination']
  urlFor: (page: number) => string
}) {
  if (pagination.page > pagination.pages) {
    return <Link href={urlFor(pagination.pages)} className={secondaryButton}>Go to last page</Link>
  }
  if (pagination.pages <= 1) return null

  return (
    <nav aria-label="Position pages" className="flex flex-wrap items-center gap-2">
      {pagination.previous === null
        ? <button type="button" disabled className={secondaryButton}>Previous</button>
        : <Link href={urlFor(pagination.previous)} className={secondaryButton}>Previous</Link>}
      <span className="px-1 font-mono text-xs text-studio-muted tabular-nums">Page {pagination.page} of {pagination.pages}</span>
      {pagination.next === null
        ? <button type="button" disabled className={primaryButton}>Next</button>
        : <Link href={urlFor(pagination.next)} className={primaryButton}>Next</Link>}
    </nav>
  )
}
