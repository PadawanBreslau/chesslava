import { usePage } from '@inertiajs/react'

import CsrfToken from '~/components/CsrfToken'
import { useTranslation } from '~/lib/i18n'

const itemClass = 'flex w-full items-center justify-center gap-2 rounded-lg border border-transparent px-3 py-2 text-sm font-medium text-studio-muted transition-colors hover:border-studio-border hover:bg-studio-accent hover:text-studio-ink lg:justify-start'

export default function SessionMenuItem() {
  const { signedIn } = usePage<{ signedIn: boolean }>().props
  const { t } = useTranslation()

  if (!signedIn) {
    return (
      <a className={itemClass} href="/accounts/sign_in">
        <span aria-hidden="true">↪</span>
        <span>{t('uiLogIn')}</span>
      </a>
    )
  }

  return (
    <form action="/accounts/sign_out" method="post">
      <CsrfToken />
      <input type="hidden" name="_method" value="delete" />
      <button type="submit" className={itemClass}>
        <span aria-hidden="true">⇥</span>
        <span>{t('uiLogOut')}</span>
      </button>
    </form>
  )
}
