import { useEffect, useState } from 'react'

import { useTranslation } from '~/lib/i18n'

export type SavedLogo = { url: string; name: string }

export default function LogoField({ logo, file, onUpload, onRemove }: {
  logo: SavedLogo | null
  file: File | null
  onUpload: (file: File) => void
  onRemove: () => void
}) {
  const { t } = useTranslation()
  const [preview, setPreview] = useState<{ file: File; url: string }>()

  useEffect(() => {
    if (!file || file.size > 2 * 1024 * 1024) return

    const reader = new FileReader()
    reader.onload = () => setPreview({ file, url: String(reader.result) })
    reader.readAsDataURL(file)
    return () => { reader.onload = null; reader.abort() }
  }, [file])

  const url = file ? (preview?.file === file ? preview.url : undefined) : logo?.url
  const name = file?.name ?? logo?.name
  const buttonClass = 'inline-flex cursor-pointer items-center rounded-full border border-studio-border bg-white px-3 py-1 text-xs font-medium hover:bg-studio-accent'

  return (
    <div className="flex flex-wrap items-center justify-between gap-3 rounded-xl border border-studio-border bg-studio-panel p-3">
      <div className="flex min-w-0 items-center gap-3">
        <div className="grid size-14 shrink-0 place-items-center overflow-hidden rounded-lg border border-studio-border bg-white">
          {url ? <img src={url} alt={t('settingsLogoPreview')} className="size-full object-contain p-1" /> : <span aria-hidden="true" className="text-2xl">♞</span>}
        </div>
        <div className="min-w-0">
          <div className="text-xs font-medium">{t('settingsLogoLabel')}</div>
          <div className="text-sm break-words text-studio-muted">{name ?? t('settingsLogoFormats')}</div>
        </div>
      </div>
      <div className="flex flex-wrap gap-1">
        <label className={`${buttonClass} focus-within:outline-2 focus-within:outline-offset-2 focus-within:outline-studio-primary`}>
          {t('settingsLogoUpload')}
          <input
            type="file"
            accept="image/png,image/jpeg,image/svg+xml"
            className="sr-only"
            onChange={(event) => {
              const file = event.currentTarget.files?.[0]
              if (file) onUpload(file)
              event.currentTarget.value = ''
            }}
          />
        </label>
        {(file || logo) && <button type="button" className={`${buttonClass} text-studio-primary`} onClick={onRemove}>{t('settingsLogoRemove')}</button>}
      </div>
    </div>
  )
}
