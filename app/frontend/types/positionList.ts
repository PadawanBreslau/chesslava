export type PositionList = {
  id: string
  name: string
  description: string | null
}

export type ListSummary = PositionList & { position_count: number }

export type MembershipProps = {
  targetListId: string | null
  memberIds: string[]
}
