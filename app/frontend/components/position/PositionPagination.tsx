import { Link } from '@inertiajs/react'

import { useTranslation } from '~/lib/i18n'
import { primaryButton, secondaryButton } from '~/lib/studio'
import type { PositionPage } from '~/types/position'

export default function PositionPagination({ pagination, urlFor }: {
  pagination: PositionPage['pagination']
  urlFor: (page: number) => string
}) {
  const { t } = useTranslation()

  if (pagination.page > pagination.pages) {
    return <Link href={urlFor(pagination.pages)} className={secondaryButton}>{t('positionPaginationLastPage')}</Link>
  }
  if (pagination.pages <= 1) return null

  return (
    <nav aria-label={t('positionPaginationLabel')} className="flex flex-wrap items-center gap-2">
      {pagination.previous === null
        ? <button type="button" disabled className={secondaryButton}>{t('positionPaginationPrevious')}</button>
        : <Link href={urlFor(pagination.previous)} className={secondaryButton}>{t('positionPaginationPrevious')}</Link>}
      <span className="px-1 font-mono text-xs text-studio-muted tabular-nums">{t('positionPaginationProgress', { page: pagination.page, total: pagination.pages })}</span>
      {pagination.next === null
        ? <button type="button" disabled className={primaryButton}>{t('positionPaginationNext')}</button>
        : <Link href={urlFor(pagination.next)} className={primaryButton}>{t('positionPaginationNext')}</Link>}
    </nav>
  )
}
