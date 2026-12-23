import { usePage } from '@inertiajs/react'

import languageNames from '~/locales/languages.json'
import positions from '~/locales/positions.json'
import settings from '~/locales/settings.json'
import studio from '~/locales/studio.json'
import taxonomyMessages from '~/locales/taxonomy.json'
import worksheet from '~/locales/worksheet.json'

export { languageNames }

type Locale = keyof typeof languageNames
type Values = Record<string, string | number>
type LocalizedText = Record<Locale, string>
const defaultLocale = 'en'
const messages = { ...studio, ...positions, ...settings, ...worksheet } satisfies Record<string, LocalizedText>
const taxonomy: Record<keyof typeof taxonomyMessages, Record<string, LocalizedText | undefined>> = taxonomyMessages

export function resolveLocale(locale: unknown): Locale {
  return typeof locale === 'string' && Object.prototype.hasOwnProperty.call(languageNames, locale)
    ? locale as Locale
    : defaultLocale
}

export function useTranslation() {
  const locale = resolveLocale(usePage<{ locale?: Locale }>().props.locale)

  function t(key: keyof typeof messages, values: Values = {}) {
    return (messages[key][locale] ?? messages[key][defaultLocale]).replace(/\{(\w+)\}/g, (token, name: string) => (
      Object.prototype.hasOwnProperty.call(values, name) ? String(values[name]) : token
    ))
  }

  function positionCount(count: number) {
    const form = new Intl.PluralRules(locale).select(count)
    const key = form === 'one' ? 'uiPositionCountOne' : form === 'few' ? 'uiPositionCountFew' : 'uiPositionCountOther'
    return t(key, { count: new Intl.NumberFormat(locale).format(count) })
  }

  return {
    locale, t, positionCount,
    taxonomy: (kind: keyof typeof taxonomy, slug: string, fallback: string) => taxonomy[kind][slug]?.[locale] ?? fallback,
  }
}
