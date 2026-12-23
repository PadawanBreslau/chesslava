import { Chess, type Square } from 'chess.js'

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

export type MoveSquares = { from: Square; to: Square }
type SolutionFrame = { fen: string; lastMove?: MoveSquares; uciMove?: string; san?: string }

export function solutionFrames(fen: string, moves: string[]): SolutionFrame[] {
  const frames: SolutionFrame[] = [{ fen }]
  if (!moves.length) return frames

  try {
    const game = new Chess(fen)
    for (const move of moves) {
      const { from, to, after, lan, san } = game.move(move)
      frames.push({ fen: after, lastMove: { from, to }, uciMove: lan, san })
    }
  } catch {
    return frames
  }

  return frames
}
