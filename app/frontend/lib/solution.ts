import { Chess } from 'chess.js'

import notation from '~/locales/notation.json'

const MOVE_NUMBER = /^\d+\.+$/
const RESULT = /^(1-0|0-1|1\/2-1\/2|\*)$/
const FIGURINES: Record<string, string> = { N: '♘', B: '♗', R: '♖', Q: '♕', K: '♔' }

export function figurineMove(move: string) {
  return move.replace(/(^|=)([NBRQK])/g, (_, prefix: string, piece: string) => prefix + FIGURINES[piece])
}

export function localizedMove(move: string, locale: keyof typeof notation) {
  const pieces = notation[locale]
  return move.replace(/(^|=)([NBRQK])/g, (_, prefix: string, piece: keyof typeof pieces) => prefix + pieces[piece])
}

export function parseSolution(solution: string | null): string[] {
  if (!solution) return []

  return solution
    .replace(/(\d+)\.+/g, '$1. ')
    .split(/\s+/)
    .filter((token) => token && !MOVE_NUMBER.test(token) && !RESULT.test(token))
}

export function solutionFens(fen: string, moves: string[]): string[] {
  const game = new Chess(fen)
  const fens = [fen]

  for (const move of moves) {
    try {
      game.move(move)
    } catch {
      break
    }
    fens.push(game.fen())
  }

  return fens
}

export function solutionHighlights(fen: string, moves: string[], step: number) {
  if (step === 0) return []

  const game = new Chess(fen)
  let move
  for (let index = 0; index < step; index += 1) move = game.move(moves[index])

  return move ? [move.from, move.to] : []
}
