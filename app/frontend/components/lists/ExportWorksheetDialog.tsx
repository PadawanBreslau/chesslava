import 'gchessboard'

import { useEffect, useId, useRef, useState } from 'react'

import { sideToMove } from '~/lib/fen'
import { useTranslation } from '~/lib/i18n'
import { primaryButton, secondaryButton } from '~/lib/studio'
import type { Position } from '~/types/position'
import type { PositionList } from '~/types/positionList'

type Diagram = Pick<Position, 'id' | 'fen' | 'solution'>
type Preview = { status: 'loading' | 'error' } | { status: 'ready'; diagrams: Diagram[] }
type Format = 'PDF' | 'JPG'

export type WorksheetBranding = { details: string[]; hasLogo: boolean; footer: string | null }

const defaultOptions = { columns: 3, student_header: true, writing_lines: true, coordinates: false, creator: false, footer: false, answer_key: false }
type Options = typeof defaultOptions
const extras = {
  student_header: 'worksheetStudentHeader',
  writing_lines: 'worksheetWritingLines',
  coordinates: 'worksheetCoordinates',
  creator: 'worksheetIncludeCreator',
  footer: 'worksheetIncludeFooter',
  answer_key: 'worksheetIncludeAnswers',
} as const
const columns = ['grid-cols-1', 'grid-cols-2', 'grid-cols-3', 'grid-cols-4']
const formats: Format[] = ['PDF', 'JPG']

function SheetPreview({ title, diagrams, options, branding }: { title: string; diagrams: Diagram[]; options: Options; branding: WorksheetBranding }) {
  const { t } = useTranslation()

  return (
    <div className="max-h-[55vh] space-y-3 overflow-y-auto rounded-lg border border-studio-border bg-white p-3 sm:p-4">
      <header className="space-y-2 border-b border-studio-border pb-2">
        {options.creator && (
          <div className="flex items-center gap-3 text-xs wrap-anywhere">
            {branding.hasLogo && <img src="/settings/logo" alt="" className="h-10 w-10 object-contain" />}
            <p>{branding.details.join(' · ')}</p>
          </div>
        )}
        <p className="font-bold wrap-anywhere">{title}</p>
        {options.student_header && (
          <div className="flex gap-4 text-xs">
            <p className="flex flex-1 gap-1">{t('worksheetName')}: <span className="flex-1 border-b border-studio-muted" /></p>
            <p className="flex gap-1">{t('worksheetDate')}: <span className="w-12 border-b border-studio-muted" /></p>
          </div>
        )}
      </header>
      <ol className={`grid gap-2 ${columns[options.columns - 1]}`}>
        {diagrams.map(({ id, fen }, index) => (
          <li key={id} className="min-w-0 space-y-1 rounded border border-studio-border p-1 sm:p-2">
            <p className="text-xs wrap-anywhere">{index + 1}. {t(sideToMove(fen) === 'White' ? 'positionWhiteToMove' : 'positionBlackToMove')}</p>
            <g-chess-board
              fen={fen}
              coordinates={options.coordinates ? 'outside' : 'hidden'}
              className="block aspect-square w-full [--square-color-dark:#bdbdb9] [--square-color-light:#f7f7f5]"
            />
            {options.writing_lines && <p className="border-b border-studio-border text-xs wrap-anywhere">{t('worksheetMove')}:</p>}
          </li>
        ))}
      </ol>
      {options.footer && branding.footer && <footer className="border-t border-studio-border pt-2 text-xs wrap-anywhere">{branding.footer}</footer>}
      {options.answer_key && (
        <section className="space-y-1 border-t-4 border-double border-studio-border pt-3">
          <h3 className="text-sm font-bold">{t('worksheetAnswerKey')}</h3>
          <ol className="list-decimal space-y-1 ps-5 text-xs wrap-anywhere">
            {diagrams.map(({ id, solution }) => <li key={id}>{solution?.trim() || t('worksheetNoSolution')}</li>)}
          </ol>
        </section>
      )}
    </div>
  )
}

const emptyBranding: WorksheetBranding = { details: [], hasLogo: false, footer: null }

export default function ExportWorksheetDialog({ list, count }: { list: PositionList; count: number }) {
  const { t, positionCount } = useTranslation()
  const dialog = useRef<HTMLDialogElement>(null)
  const pendingRequest = useRef<AbortController | null>(null)
  const titleId = useId()
  const [options, setOptions] = useState(defaultOptions)
  const [format, setFormat] = useState<Format>('PDF')
  const [preview, setPreview] = useState<Preview>({ status: 'loading' })
  const [branding, setBranding] = useState(emptyBranding)
  const path = `/lists/${list.slug}/worksheet`
  const query = new URLSearchParams(Object.entries(options).map(([key, value]) => [key, String(value)]))
  const downloadLabel = t('worksheetDownload', { format })

  useEffect(() => () => pendingRequest.current?.abort(), [])

  async function loadPreview() {
    pendingRequest.current?.abort()
    const request = new AbortController()
    pendingRequest.current = request
    setPreview({ status: 'loading' })

    try {
      const [response, brandingResponse] = await Promise.all([
        fetch(`${path}.json`, { signal: request.signal }),
        fetch(`${path}/branding.json`, { signal: request.signal }),
      ])
      if (!response.ok || !brandingResponse.ok) throw new Error('Worksheet preview failed')
      const [diagrams, nextBranding] = await Promise.all([response.json() as Promise<Diagram[]>, brandingResponse.json() as Promise<WorksheetBranding>])
      if (!request.signal.aborted) {
        setBranding(nextBranding)
        setPreview({ status: 'ready', diagrams })
      }
    } catch {
      if (!request.signal.aborted) setPreview({ status: 'error' })
    }
  }

  return (
    <>
      <button
        type="button"
        className={primaryButton}
        disabled={!count}
        onClick={() => {
          dialog.current?.showModal()
          void loadPreview()
        }}
      >
        {t('worksheetExport')}
      </button>
      <dialog
        ref={dialog}
        aria-labelledby={titleId}
        onClose={() => {
          pendingRequest.current?.abort()
          setBranding(emptyBranding)
          setPreview({ status: 'loading' })
        }}
        className="m-auto max-h-[calc(100%-2rem)] w-[calc(100%-2rem)] max-w-5xl overflow-y-auto rounded-xl border border-studio-border bg-white p-4 text-studio-ink backdrop:bg-studio-ink/40 sm:p-6"
      >
        <header className="mb-4 flex flex-wrap items-start justify-between gap-2 border-b border-studio-border pb-4">
          <div className="min-w-0">
            <h2 id={titleId} className="text-xl font-bold wrap-anywhere">{t('worksheetTitle', { name: list.name })}</h2>
            <p className="text-sm text-studio-muted">
              {positionCount(preview.status === 'ready' ? preview.diagrams.length : count)} · {t('worksheetSubtitle')}
            </p>
          </div>
          <button type="button" className={secondaryButton} onClick={() => dialog.current?.close()}>{t('uiCancel')}</button>
        </header>
        <div className="grid gap-6 lg:grid-cols-[1fr_2fr]">
          <div className="space-y-4">
            <fieldset>
              <legend className="mb-2 text-sm font-semibold">{t('worksheetColumns')}</legend>
              <div className="grid grid-cols-4 gap-1">
                {[1, 2, 3, 4].map((value) => (
                  <button
                    key={value}
                    type="button"
                    aria-pressed={options.columns === value}
                    className={options.columns === value ? primaryButton : secondaryButton}
                    onClick={() => setOptions((previous) => ({ ...previous, columns: value }))}
                  >
                    {value}
                  </button>
                ))}
              </div>
            </fieldset>
            <fieldset>
              <legend className="mb-2 text-sm font-semibold">{t('worksheetFormat')}</legend>
              <div className="grid grid-cols-2 gap-2">
                {formats.map((value) => (
                  <button
                    key={value}
                    type="button"
                    aria-pressed={format === value}
                    className={format === value ? primaryButton : secondaryButton}
                    onClick={() => setFormat(value)}
                  >
                    {value}
                  </button>
                ))}
              </div>
              <p className="mt-1 text-xs text-studio-muted">{t(format === 'PDF' ? 'worksheetPdfHint' : 'worksheetJpgHint')}</p>
            </fieldset>
            <fieldset className="space-y-2 border-b border-studio-border pb-4">
              <legend className="mb-1 text-sm font-semibold">{t('worksheetExtras')}</legend>
              {(Object.keys(extras) as Array<keyof typeof extras>).map((name) => (
                <label key={name} className="flex items-center gap-2 text-sm">
                  <input
                    type="checkbox"
                    checked={options[name]}
                    onChange={(event) => {
                      const checked = event.target.checked
                      setOptions((previous) => ({ ...previous, [name]: checked }))
                    }}
                    className="rounded border-studio-border text-studio-primary focus:ring-studio-primary"
                  />
                  {t(extras[name])}
                </label>
              ))}
            </fieldset>
            {preview.status === 'ready' && preview.diagrams.length > 0 ? (
              <a className={`${primaryButton} block text-center`} href={`${path}.${format.toLowerCase()}?${query}`}>{downloadLabel}</a>
            ) : (
              <button type="button" className={`${primaryButton} w-full`} disabled>{downloadLabel}</button>
            )}
          </div>
          <section aria-label={t('worksheetPreview')} className="min-w-0 space-y-2">
            <div className="flex flex-wrap justify-between gap-2 text-xs text-studio-muted">
              <p className="font-semibold uppercase">{t('worksheetPreview')}</p>
              <p>{t('worksheetPreviewDetails', { count: options.columns, format })}</p>
            </div>
            {preview.status === 'loading' && <p role="status">{t('worksheetLoading')}</p>}
            {preview.status === 'error' && (
              <div className="space-y-2 text-sm">
                <p role="alert">{t('worksheetPreviewFailed')}</p>
                <button type="button" className={secondaryButton} onClick={() => void loadPreview()}>{t('worksheetRetry')}</button>
              </div>
            )}
            {preview.status === 'ready' && (preview.diagrams.length > 0
              ? <SheetPreview title={list.name} diagrams={preview.diagrams} options={options} branding={branding} />
              : <p>{t('uiEmptyList')}</p>)}
          </section>
        </div>
      </dialog>
    </>
  )
}
