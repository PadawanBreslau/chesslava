import { Head, router } from '@inertiajs/react'

import SignInForm from '~/components/SignInForm'
import { languageNames, useTranslation } from '~/lib/i18n'

export default function Home({ signedIn }: { signedIn: boolean }) {
  const { locale, t } = useTranslation()

  return (
    <div className="min-h-screen bg-studio-bg text-studio-ink">
      <Head title={`Chesslava — ${t('uiPuzzleStudio')}`} />
      <div className="mx-auto flex min-h-screen max-w-6xl flex-col px-6 py-6 sm:px-10">
        <header className="flex flex-wrap items-center justify-between gap-6 border-b border-studio-border pb-6">
          <a href="/" className="flex items-center gap-3 text-xl font-bold tracking-tight">
            <span aria-hidden="true" className="grid size-11 place-items-center rounded-xl bg-studio-primary text-3xl text-white">♞</span>
            Chesslava
          </a>
          <div className="flex items-center gap-3">
            <label htmlFor="home-language" className="text-sm font-medium">{t('homeLanguage')}</label>
            <select id="home-language" value={locale} onChange={(event) => router.get('/', { locale: event.target.value })}
              className="rounded-xl border-studio-border bg-white text-sm focus:border-studio-primary focus:ring-studio-primary">
              {Object.entries(languageNames).map(([code, name]) => <option key={code} value={code}>{name}</option>)}
            </select>
          </div>
        </header>

        <main className={`grid flex-1 items-center gap-12 py-16 ${signedIn ? '' : 'lg:grid-cols-[1.3fr_1fr]'}`}>
          <section aria-labelledby="home-heading" className="max-w-2xl">
            <p className="mb-4 text-sm font-semibold tracking-wide text-studio-primary">{t('uiPuzzleStudio')}</p>
            <h1 id="home-heading" className="text-4xl font-bold leading-tight tracking-tight sm:text-5xl">{t('homeTitle')}</h1>
            <p className="mt-6 text-lg leading-relaxed text-studio-muted">{t('homeDescription')}</p>
            <a href="/positions"
              className="mt-8 inline-flex min-h-16 w-full items-center justify-center gap-4 rounded-2xl bg-blue-700 px-8 py-5 text-center text-lg font-bold text-white shadow-sm transition-colors hover:bg-blue-800 focus-visible:outline-2 focus-visible:outline-offset-4 focus-visible:outline-blue-700 sm:w-auto">
              {t('uiBrowseLibrary')} <span aria-hidden="true">→</span>
            </a>
            <p className="mt-4 text-sm text-studio-muted">{t('homeGuestAccess')}</p>
          </section>

          {!signedIn && <SignInForm />}
        </main>

        <footer className="flex flex-wrap justify-between gap-2 border-t border-studio-border pt-4 text-sm text-studio-muted">
          <span>Chesslava, 2027</span>
          <span>Version 1.0.0</span>
        </footer>
      </div>
    </div>
  )
}
