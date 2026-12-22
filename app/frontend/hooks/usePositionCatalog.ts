import { useEffect, useState } from 'react'

type CatalogItem = { id: string; slug: string; name: string }
type CatalogCategory = CatalogItem & { subcategories: CatalogItem[] }
export type PositionCatalog = { levels: CatalogItem[]; categories: CatalogCategory[] }

async function getCatalogItems<T>(path: string, signal: AbortSignal): Promise<T[]> {
  const response = await fetch(path, { signal, headers: { Accept: 'application/json' } })
  if (!response.ok) throw new Error('Unable to load filter options')
  return response.json()
}

export function usePositionCatalog() {
  const [catalog, setCatalog] = useState<PositionCatalog>()
  const [failed, setFailed] = useState(false)
  const [attempt, setAttempt] = useState(0)

  useEffect(() => {
    const controller = new AbortController()
    Promise.all([
      getCatalogItems<PositionCatalog['levels'][number]>('/api/v1/levels', controller.signal),
      getCatalogItems<CatalogCategory>('/api/v1/categories', controller.signal),
    ]).then(([levels, categories]) => {
      if (!controller.signal.aborted) setCatalog({ levels, categories })
    }).catch(() => {
      if (!controller.signal.aborted) setFailed(true)
    })
    return () => controller.abort()
  }, [attempt])

  function retry() {
    setFailed(false)
    setAttempt((value) => value + 1)
  }

  return { catalog, failed, retry }
}
