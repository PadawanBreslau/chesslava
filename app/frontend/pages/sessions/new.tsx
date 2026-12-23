import { Head } from '@inertiajs/react'

import SignInForm from '~/components/SignInForm'
import { useTranslation } from '~/lib/i18n'

export default function SignIn({ alert }: { alert: string | null }) {
  const { t } = useTranslation()

  return (
    <div className="grid min-h-screen place-items-center bg-studio-panel p-6 text-studio-ink">
      <Head title={t('sessionSignInTitle')} />
      <main className="flex w-full max-w-md flex-col gap-6">
        <header className="flex flex-col items-center gap-2 text-center">
          <span aria-hidden="true" className="grid size-12 place-items-center rounded-xl bg-studio-primary text-3xl text-white">♞</span>
          <div>
            <h1 className="text-2xl font-bold tracking-tight">ChessCoach Studio</h1>
            <p className="text-sm text-studio-muted">{t('sessionStudioSubtitle')}</p>
          </div>
        </header>

        <SignInForm alert={alert} />

        <footer className="text-center text-xs text-studio-muted">
          {t('sessionFooter')}
        </footer>
      </main>
    </div>
  )
}
