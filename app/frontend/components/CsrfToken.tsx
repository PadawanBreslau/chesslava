export default function CsrfToken() {
  const token = typeof document === 'undefined'
    ? undefined
    : document.querySelector<HTMLMetaElement>('meta[name="csrf-token"]')?.content

  return <input type="hidden" name="authenticity_token" value={token ?? ''} />
}
