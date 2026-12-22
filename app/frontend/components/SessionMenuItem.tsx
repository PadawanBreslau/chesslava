import { usePage } from '@inertiajs/react'

import CsrfToken from '~/components/CsrfToken'

const itemClass = 'block w-full rounded-xl px-3 py-2 text-left text-sm font-semibold text-studio-primary hover:bg-studio-accent'

export default function SessionMenuItem() {
  const { signedIn } = usePage<{ signedIn: boolean }>().props

  if (!signedIn) return <a className={itemClass} href="/accounts/sign_in">Log in</a>

  return (
    <form action="/accounts/sign_out" method="post">
      <CsrfToken />
      <input type="hidden" name="_method" value="delete" />
      <button type="submit" className={itemClass}>Log out</button>
    </form>
  )
}
