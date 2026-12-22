import type { CSSProperties } from 'react'

export const boardThemes = {
  terracotta: { name: 'Terracotta Classic', light: '#F6EFEA', dark: '#C89B84' },
  'tournament-green': { name: 'Tournament Green', light: '#EEEED2', dark: '#769656' },
  'slate-blue': { name: 'Slate Blue', light: '#DEE3E6', dark: '#8CA2AD' },
  walnut: { name: 'Walnut Wood', light: '#F0D9B5', dark: '#B58863' },
}

export type BoardTheme = keyof typeof boardThemes
export type Notation = 'letters' | 'figurine'

export type StudioPreferences = {
  studioPreferences: { board_theme: BoardTheme; notation: Notation } | null
}

export function boardThemeStyle(theme: BoardTheme = 'terracotta') {
  const { light, dark } = boardThemes[theme]
  return {
    '--color-studio-board-light': light,
    '--color-studio-board-dark': dark,
  } as CSSProperties
}
