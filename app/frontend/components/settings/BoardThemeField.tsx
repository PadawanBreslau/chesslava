import 'gchessboard'

import { boardThemes, boardThemeStyle, type BoardTheme } from '~/lib/boardThemes'

const previewFen = 'r2q1rk1/pp2bppp/2n1bn2/3pp3/4P3/2NNBP2/PPPQ2PP/2KR1B1R w - - 0 1'

export default function BoardThemeField({ value, onChange }: { value: BoardTheme; onChange: (theme: BoardTheme) => void }) {
  return (
    <div className="grid gap-6 md:grid-cols-12 md:items-start">
      <fieldset className="grid gap-3 sm:grid-cols-2 md:col-span-7">
        <legend className="sr-only">Board palette</legend>
        {(Object.keys(boardThemes) as BoardTheme[]).map((theme) => (
          <label key={theme} className="cursor-pointer">
            <input type="radio" name="board_theme" value={theme} checked={value === theme} onChange={() => onChange(theme)} className="peer sr-only" />
            <span className="flex h-full items-center gap-3 rounded-xl border border-studio-border p-3 hover:bg-studio-panel peer-checked:border-studio-primary peer-checked:bg-studio-panel peer-focus-visible:outline-2 peer-focus-visible:outline-offset-2 peer-focus-visible:outline-studio-primary">
              <span aria-hidden="true" className="grid size-10 shrink-0 grid-cols-2 grid-rows-2 overflow-hidden rounded border border-studio-border" style={boardThemeStyle(theme)}>
                <span className="bg-studio-board-light" /><span className="bg-studio-board-dark" />
                <span className="bg-studio-board-dark" /><span className="bg-studio-board-light" />
              </span>
              <span className="text-sm font-semibold">
                {boardThemes[theme].name}
                <span aria-hidden="true" className="block font-mono text-xs font-normal text-studio-muted">{value === theme ? 'Active' : 'Select'}</span>
              </span>
            </span>
          </label>
        ))}
      </fieldset>
      <div className="space-y-2 rounded-xl border border-studio-border bg-studio-panel p-3 md:col-span-5">
        <div className="flex flex-wrap justify-between gap-1 text-xs font-medium">
          <span className="tracking-wider text-studio-muted uppercase">Live preview</span>
          <span className="text-studio-primary">{boardThemes[value].name}</span>
        </div>
        <g-chess-board
          aria-hidden="true"
          fen={previewFen}
          style={boardThemeStyle(value)}
          className="pointer-events-none block aspect-square w-full overflow-hidden rounded border border-studio-border [--square-color-dark:var(--color-studio-board-dark)] [--square-color-light:var(--color-studio-board-light)]"
        />
      </div>
    </div>
  )
}
