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
  average_vote: number | null
  votes?: { id: string; account_id: string; stars: number }[]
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
