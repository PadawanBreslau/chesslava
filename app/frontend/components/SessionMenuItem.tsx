import { usePage } from '@inertiajs/react'

import CsrfToken from '~/components/CsrfToken'

const itemClass = 'flex w-full items-center gap-2 rounded-lg border border-transparent px-3 py-2 text-left text-sm font-medium text-studio-muted transition-colors hover:border-studio-border hover:bg-studio-panel hover:text-studio-ink'

export default function SessionMenuItem() {
  const { signedIn } = usePage<{ signedIn: boolean }>().props

  if (!signedIn) {
    return (
      <a className={itemClass} href="/accounts/sign_in">
        <span aria-hidden="true">↪</span>
        <span>Sign in</span>
      </a>
    )
  }

  return (
    <form action="/accounts/sign_out" method="post" className="w-full">
      <CsrfToken />
      <input type="hidden" name="_method" value="delete" />
      <button type="submit" className={itemClass}>
        <span aria-hidden="true">⇥</span>
        <span>Log out</span>
      </button>
    </form>
  )
}
