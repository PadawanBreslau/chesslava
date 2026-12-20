export function sideToMove(fen: string): 'White' | 'Black' {
  return fen.split(' ')[1] === 'b' ? 'Black' : 'White'
}
