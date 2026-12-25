import { Head, useForm } from '@inertiajs/react'
import type { ReactNode } from 'react'

import { PositionsLayout } from '~/components/PositionsLayout'
import BoardThemeField from '~/components/settings/BoardThemeField'
import LogoField, { type SavedLogo } from '~/components/settings/LogoField'
import type { BoardTheme, Notation } from '~/lib/boardThemes'
import { languageNames, useTranslation } from '~/lib/i18n'
import notationLetters from '~/locales/notation.json'
import { primaryButton, secondaryButton } from '~/lib/studio'

const creatorFields = [
  { field: 'creator_name', label: 'settingsCreatorName', placeholder: 'settingsCreatorNameExample' },
  { field: 'creator_club', label: 'settingsCreatorClub', placeholder: 'settingsCreatorClubExample' },
  { field: 'creator_role', label: 'settingsCreatorRole', placeholder: 'settingsCreatorRoleExample' },
  { field: 'creator_contact', label: 'settingsCreatorContact', placeholder: 'settingsCreatorContactExample' },
] as const

type Settings = Record<typeof creatorFields[number]['field'] | 'printable_footer_note', string | null> & {
  preferred_language: string
  notation: Notation
  board_theme: BoardTheme
  position_grid_columns: number
  no_confirmation_needed: boolean
}

const notations = { letters: 'settingsNotationLetters', figurine: 'settingsNotationFigurine' } as const
const controlClass = 'w-full rounded-lg border-studio-border bg-studio-bg text-sm focus:border-studio-primary focus:ring-studio-primary'

function formValues(values: Settings, remove_logo = false) {
  return { ...values, logo: null as File | null, remove_logo }
}

export default function Show({ settings, defaults }: { settings: Settings & { logo: SavedLogo | null }; defaults: Settings }) {
  const { locale, t } = useTranslation()
  const { logo, ...values } = settings
  const form = useForm(formValues(values))

  return (
    <PositionsLayout>
      <Head title={t('uiSettings')} />
      <form onSubmit={(event) => {
        event.preventDefault()
        form.transform(({ logo, ...fields }) => ({
          _method: 'patch',
          settings: { ...fields, ...(logo ? { logo } : {}) },
        }))
        form.post('/settings', {
          forceFormData: true,
          preserveScroll: true,
          onSuccess: () => { form.setData('logo', null); form.setData('remove_logo', false) },
        })
      }}>
        <header className="sticky top-0 z-20 flex flex-wrap items-center justify-between gap-3 border-b border-studio-border bg-white px-6 py-3">
          <div className="flex items-center gap-3">
            <h1 className="text-lg font-bold">{t('uiSettings')}</h1>
            <span role="status">{form.recentlySuccessful && <span className="rounded-full bg-studio-accent px-3 py-1 text-xs font-medium text-studio-primary">{t('settingsSaved')}</span>}</span>
          </div>
          <div className="flex flex-wrap items-center gap-2">
            <button type="button" className={secondaryButton} disabled={form.processing} onClick={() => {
              form.setData(formValues(defaults, true))
              form.clearErrors()
            }}>{t('settingsResetDefaults')}</button>
            <button type="submit" className={primaryButton} disabled={form.processing}>
              {form.processing ? t('settingsSaving') : t('settingsSaveChanges')}
            </button>
          </div>
        </header>
        <main className="p-6">
          <fieldset disabled={form.processing} className="min-w-0 max-w-4xl space-y-6">
            <legend className="sr-only">{t('settingsAccountLegend')}</legend>
            {form.hasErrors && (
              <ul role="alert" className="space-y-1 rounded-xl border border-studio-primary bg-white p-3 text-sm text-studio-primary">
                {Object.entries(form.errors).map(([field, messages]) => (
                  <li key={field}>{(Array.isArray(messages) ? messages : [messages]).join(', ')}</li>
                ))}
              </ul>
            )}
            <Panel title={t('settingsCreatorTitle')} icon="♙" description={t('settingsCreatorDescription')}>
              <LogoField
                logo={form.data.remove_logo ? null : logo}
                file={form.data.logo}
                onUpload={(file) => form.setData((current) => ({ ...current, logo: file, remove_logo: false }))}
                onRemove={() => form.setData((current) => ({ ...current, logo: null, remove_logo: true }))}
              />
              <div className="grid gap-4 sm:grid-cols-2">
                {creatorFields.map(({ field, label, placeholder }) => (
                  <label key={field} className="space-y-1 text-xs font-medium">
                    <span>{t(label)}</span>
                    <input type="text" maxLength={255} className={controlClass} value={form.data[field] ?? ''} placeholder={t(placeholder)} onChange={(event) => form.setData(field, event.target.value)} />
                  </label>
                ))}
                <label className="space-y-1 text-xs font-medium sm:col-span-2">
                  <span>{t('settingsFooterNote')}</span>
                  <textarea rows={2} maxLength={2000} className={controlClass} value={form.data.printable_footer_note ?? ''} placeholder={t('settingsFooterNotePlaceholder')} onChange={(event) => form.setData('printable_footer_note', event.target.value)} />
                </label>
              </div>
            </Panel>
            <Panel title={t('settingsLanguageTitle')} icon="文" description={t('settingsLanguageDescription')}>
              <div className="grid items-start gap-4 sm:grid-cols-2">
                <label className="space-y-1 text-xs font-medium">
                  <span>{t('settingsInterfaceLanguage')}</span>
                  <select className={controlClass} value={form.data.preferred_language} onChange={(event) => form.setData('preferred_language', event.target.value)}>
                    {Object.entries(languageNames).map(([code, label]) => <option key={code} value={code}>{label}</option>)}
                  </select>
                </label>
                <fieldset className="flex flex-wrap gap-1">
                  <legend className="mb-1 text-xs font-medium">{t('settingsAlgebraicNotation')}</legend>
                  {(Object.keys(notations) as Notation[]).map((notation) => (
                    <label className="cursor-pointer" key={notation}>
                      <input type="radio" name="notation" value={notation} className="peer sr-only" checked={form.data.notation === notation} onChange={() => form.setData('notation', notation)} />
                      <span className="block rounded-full border border-studio-border px-3 py-2 text-xs font-medium hover:bg-studio-accent peer-checked:border-studio-primary peer-checked:bg-studio-primary peer-checked:text-white peer-focus-visible:outline-2 peer-focus-visible:outline-offset-2 peer-focus-visible:outline-studio-primary">
                        {t(notations[notation], notation === 'letters' ? notationLetters[locale] : {})}
                      </span>
                    </label>
                  ))}
                </fieldset>
              </div>
            </Panel>
            <Panel title={t('settingsBoardTitle')} icon="▦" description={t('settingsBoardDescription')}>
              <BoardThemeField value={form.data.board_theme} onChange={(theme) => form.setData('board_theme', theme)} />
            </Panel>
            <Panel title={t('settingsGridTitle')} icon="▦" description={t('settingsGridDescription')}>
              <label className="block max-w-xs space-y-1 text-xs font-medium">
                <span>{t('settingsGridColumns')}</span>
                <select className={controlClass} value={form.data.position_grid_columns} onChange={(event) => form.setData('position_grid_columns', Number(event.target.value))}>
                  {[2, 3, 4, 5, 6, 7, 8].map((columns) => <option key={columns} value={columns}>{columns}</option>)}
                </select>
              </label>
            </Panel>
            <Panel title={t('settingsListTitle')} icon="≡" description={t('settingsListDescription')}>
              <label className="flex items-center gap-2 text-sm font-medium">
                <input type="checkbox" className="rounded border-studio-border text-studio-primary focus:ring-studio-primary" checked={form.data.no_confirmation_needed} onChange={(event) => form.setData('no_confirmation_needed', event.target.checked)} />
                {t('settingsNoConfirmationNeeded')}
              </label>
            </Panel>
          </fieldset>
        </main>
      </form>
    </PositionsLayout>
  )
}

function Panel({ title, icon, description, children }: { title: string; icon: string; description: string; children: ReactNode }) {
  return (
    <section className="space-y-4 rounded-xl border border-studio-border bg-white p-4 sm:p-6">
      <header className="space-y-1 border-b border-studio-border pb-3">
        <h2 className="flex items-center gap-2 text-lg font-semibold"><span aria-hidden="true" className="text-studio-primary">{icon}</span>{title}</h2>
        <p className="text-sm text-studio-muted">{description}</p>
      </header>
      {children}
    </section>
  )
}
