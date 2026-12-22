export type Position = {
  id: string
  ordinal_number: number
  fen: string
  solution: string | null
  player_white: string | null
  player_black: string | null
  place: string | null
  year: number | null
  description: string | null
  source: string | null
}

export type PositionPage = {
  positions: Position[]
  pagination: {
    page: number
    pages: number
    count: number
    previous: number | null
    next: number | null
  }
}
