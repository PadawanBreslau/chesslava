import { useEffect, useEffectEvent } from 'react'

export function usePlaybackKeys(previous: () => void, next: () => void, enabled: boolean) {
  const navigate = useEffectEvent((event: KeyboardEvent) => {
    if (event.defaultPrevented || event.isComposing || event.altKey || event.ctrlKey || event.metaKey || event.shiftKey) return
    if (event.key !== 'ArrowLeft' && event.key !== 'ArrowRight') return
    if (event.composedPath().some((target) => target instanceof HTMLElement &&
      (target.isContentEditable || target.matches('input, select, textarea, dialog, [role="combobox"], [role="listbox"]')))) return

    event.preventDefault()
    if (event.key === 'ArrowLeft') previous()
    else next()
  })

  useEffect(() => {
    if (!enabled) return

    const handleKey = (event: KeyboardEvent) => navigate(event)
    window.addEventListener('keydown', handleKey)
    return () => window.removeEventListener('keydown', handleKey)
  }, [enabled])
}
