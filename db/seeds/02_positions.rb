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

positions.concat([
  { fen: "6k1/5ppp/8/8/8/8/5PPP/6K1 w - - 0 1", solution: "Kf1", description: "King and pawn endgame.", level: "Beginner", subcategory: "Forks" },
  { fen: "7k/8/6p1/5p2/5P2/6P1/5K2/8 w - - 0 1", solution: "Kf3", description: "Opposition in a pawn ending.", level: "Beginner", subcategory: "Forks" },
  { fen: "8/8/8/3k4/8/3K4/8/8 w - - 0 1", solution: "Ke3", description: "Centralize the king.", level: "Beginner", subcategory: "Forks" },
  { fen: "8/5pk1/6p1/8/8/6P1/5PK1/8 w - - 0 1", solution: "Kf3", description: "King activity wins time.", level: "Beginner", subcategory: "Forks" },
  { fen: "8/8/2p5/2p5/2P5/2P5/3K4/3k4 w - - 0 1", solution: "Kc3", description: "Pawn breakthrough.", level: "Beginner", subcategory: "Forks" },
  { fen: "r3k2r/ppp2ppp/2n5/8/8/2N5/PPP2PPP/R3K2R w KQkq - 0 1", solution: "O-O", description: "Castle into safety.", level: "Intermediate", subcategory: "Checkmate" },
  { fen: "r1b1k2r/pppp1ppp/2n2n2/4p3/2B1P3/2N5/PPPP1PPP/R1B1K2R w KQkq - 0 1", solution: "O-O", description: "Develop and castle.", level: "Beginner", subcategory: "Checkmate" },
  { fen: "rnbq1rk1/ppp2ppp/3b1n2/3pp3/3PP3/2N1BN2/PPP2PPP/R2QKB1R w KQ - 0 1", solution: "exd5", description: "Open the center.", level: "Intermediate", subcategory: "Checkmate" },
  { fen: "2r3k1/5ppp/p7/1p2P3/3P4/1P3P2/P4PPP/2R3K1 w - - 0 1", solution: "d5", description: "Create a passed pawn.", level: "Intermediate", subcategory: "Checkmate" },
  { fen: "8/8/4k3/3p4/3P4/4K3/8/8 w - - 0 1", solution: "Kf3", description: "Take the opposition.", level: "Beginner", subcategory: "Checkmate" },
  { fen: "6k1/5ppp/8/8/8/8/5PPP/6K1 b - - 1 1", solution: "Kf8", description: "Hold the pawn ending.", level: "Beginner", subcategory: "Forks" },
  { fen: "7k/8/6p1/5p2/5P2/6P1/5K2/8 b - - 1 1", solution: "Kg7", description: "Keep the kingside closed.", level: "Beginner", subcategory: "Forks" },
  { fen: "8/8/8/3k4/8/3K4/8/8 b - - 1 1", solution: "Kc4", description: "Approach the opposition.", level: "Beginner", subcategory: "Forks" },
  { fen: "8/5pk1/6p1/8/8/6P1/5PK1/8 b - - 1 1", solution: "Kf6", description: "Activate the king.", level: "Beginner", subcategory: "Forks" },
  { fen: "8/8/2p5/2p5/2P5/2P5/3K4/3k4 b - - 1 1", solution: "Kc2", description: "Stop the breakthrough.", level: "Intermediate", subcategory: "Forks" },
  { fen: "r3k2r/ppp2ppp/2n5/8/8/2N5/PPP2PPP/R3K2R b KQkq - 1 1", solution: "O-O", description: "Complete development.", level: "Intermediate", subcategory: "Checkmate" },
  { fen: "r1b1k2r/pppp1ppp/2n2n2/4p3/2B1P3/2N5/PPPP1PPP/R1B1K2R b KQkq - 1 1", solution: "O-O", description: "Secure the king.", level: "Beginner", subcategory: "Checkmate" },
  { fen: "rnbq1rk1/ppp2ppp/3b1n2/3pp3/3PP3/2N1BN2/PPP2PPP/R2QKB1R b KQ - 1 1", solution: "exd4", description: "Challenge the center.", level: "Intermediate", subcategory: "Checkmate" },
  { fen: "2r3k1/5ppp/p7/1p2P3/3P4/1P3P2/P4PPP/2R3K1 b - - 1 1", solution: "b4", description: "Fix the queenside pawns.", level: "Intermediate", subcategory: "Checkmate" },
  { fen: "8/8/4k3/3p4/3P4/4K3/8/8 b - - 1 1", solution: "Kd6", description: "Keep the opposition.", level: "Beginner", subcategory: "Checkmate" }
].each_with_index { |position, index| position[:ordinal_number] = index + 5 })

positions.each do |attributes|
  position = Position.find_or_initialize_by(ordinal_number: attributes[:ordinal_number])
  position.update!(attributes.slice(:fen, :solution, :description, :source).merge(source: "Chesslava seed"))
  position.levels = [ Level.find_by!(slug: attributes[:level].parameterize) ]
  subcategory = Subcategory.find_by!(name: attributes[:subcategory])
  position.subcategories = [ subcategory ]
  position.direct_categories = [ Category.find_by!(name: %w[Tactics Endgames Opening Strategy][position.ordinal_number % 4]) ]
end
