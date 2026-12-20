import { Chess } from 'chess.js'

const MOVE_NUMBER = /^\d+\.+$/
const RESULT = /^(1-0|0-1|1\/2-1\/2|\*)$/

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
