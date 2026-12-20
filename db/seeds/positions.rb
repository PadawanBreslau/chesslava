positions = [
  { ordinal_number: 1, fen: "r1bqkb1r/pppp1ppp/2n2n2/4p2Q/2B1P3/8/PPPP1PPP/RNB1K1NR w KQkq - 4 4",
    solution: "Qxf7#", description: "Scholar's mate.", level: "Beginner", subcategory: "Checkmate" },
  { ordinal_number: 2, fen: "6k1/5ppp/8/8/8/8/5PPP/R5K1 w - - 0 1",
    solution: "Ra8#", description: "Back rank mate.", level: "Beginner", subcategory: "Checkmate" },
  { ordinal_number: 3, fen: "6rk/6pp/8/6N1/8/8/8/6K1 w - - 0 1",
    solution: "Nf7#", description: "Smothered mate.", level: "Intermediate", subcategory: "Checkmate" },
  { ordinal_number: 4, fen: "r3k3/8/8/1N6/8/8/8/4K3 w - - 0 1",
    solution: "1. Nc7+ Kd8 2. Nxa8", description: "Royal fork.", level: "Intermediate", subcategory: "Forks" }
]

positions.each do |attributes|
  position = Position.find_or_initialize_by(ordinal_number: attributes[:ordinal_number])
  position.update!(attributes.slice(:fen, :solution, :description, :source).merge(source: "Chesslava seed"))
  position.levels = [ Level.find_by!(name: attributes[:level]) ]
  position.subcategories = [ Subcategory.find_by!(name: attributes[:subcategory]) ]
end
