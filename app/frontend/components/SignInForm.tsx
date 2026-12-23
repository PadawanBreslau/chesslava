import { useState } from 'react'

import CsrfToken from '~/components/CsrfToken'
import { useTranslation } from '~/lib/i18n'

const fieldClass = 'w-full rounded-xl border border-studio-border bg-studio-bg px-3 py-2 text-sm focus:border-studio-primary focus:ring-1 focus:ring-studio-primary'

export default function SignInForm({ alert = null }: { alert?: string | null }) {
  const { t } = useTranslation()
  const [showPassword, setShowPassword] = useState(false)

  return (
    <section aria-labelledby="sign-in-heading" className="rounded-xl border border-studio-border bg-white p-6">
      <header className="mb-4 border-b border-studio-border pb-3">
        <h2 id="sign-in-heading" className="text-lg font-semibold">{t('sessionSignIn')}</h2>
        <p className="mt-1 text-sm text-studio-muted">{t('sessionSignInDescription')}</p>
      </header>

      <form action="/accounts/sign_in" method="post" className="flex flex-col gap-4">
        <CsrfToken />
        {alert && (
          <p role="alert" className="rounded-xl border border-red-700 bg-studio-panel px-3 py-2 text-sm text-red-800">{alert}</p>
        )}
        <div className="space-y-1">
          <label htmlFor="account-email" className="block text-xs font-medium">{t('sessionEmail')}</label>
          <input id="account-email" type="email" name="account[email]" autoComplete="username" required
            placeholder={t('sessionEmailExample')} className={fieldClass} />
        </div>
        <div className="space-y-1">
          <label htmlFor="account-password" className="block text-xs font-medium">{t('sessionPassword')}</label>
          <div className="relative">
            <input id="account-password" type={showPassword ? 'text' : 'password'} name="account[password]"
              autoComplete="current-password" required placeholder={t('sessionPasswordPlaceholder')} className={`${fieldClass} pr-24`} />
            <button type="button" onClick={() => setShowPassword(!showPassword)} aria-controls="account-password"
              aria-label={showPassword ? t('sessionHidePassword') : t('sessionShowPassword')}
              className="absolute inset-y-0 right-1 my-1 rounded-lg px-2 text-xs font-semibold text-studio-primary hover:bg-studio-accent">
              {showPassword ? t('sessionHide') : t('sessionShow')}
            </button>
          </div>
        </div>
        <button type="submit" className="rounded-full bg-studio-primary px-4 py-2 text-sm font-semibold text-white hover:bg-studio-ink">
          {t('sessionSignIn')}
        </button>
      </form>
    </section>
  )
}
