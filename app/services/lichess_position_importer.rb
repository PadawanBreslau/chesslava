require "chess"

class LichessPositionImporter
  THEME_SLUGS = {
    "attackingF2F7" => "attacking-f2-or-f7",
    "capturingDefender" => "capture-the-defender",
    "crushing" => "crushing-advantage",
    "discoveredAttack" => "discovered-attacks",
    "endgame" => "endgame-tactics",
    "fork" => "forks",
    "long" => "long-puzzle",
    "mate" => "checkmate",
    "mateIn5" => "mate-in-5-or-more",
    "middlegame" => "middlegame-tactics",
    "morphysMate" => "morphy-mate",
    "oneMove" => "one-move-puzzle",
    "opening" => "opening-tactics",
    "pawnEndgame" => "king-and-pawn",
    "pillsburysMate" => "pillsbury-mate",
    "pin" => "pins",
    "queenRookEndgame" => "queen-and-rook",
    "rookEndgame" => "rook-endgames",
    "short" => "short-puzzle",
    "swallowstailMate" => "swallows-tail-mate",
    "underPromotion" => "underpromotion",
    "veryLong" => "very-long-puzzle"
  }.freeze

  def call(rows)
    return if rows.empty?

    Position.transaction do
      # Serialize ordinal allocation with other position inserts.
      Position.connection.execute("LOCK TABLE positions IN SHARE ROW EXCLUSIVE MODE")
      @ordinal_number = Position.maximum(:ordinal_number).to_i
      rows.each { |entry| import(entry.fetch("row")) }
    end
  end

  private

  def import(row)
    return if row.fetch("Popularity").negative?

    external_id = row.fetch("PuzzleId")
    raise ArgumentError, "Invalid Lichess puzzle ID" unless /\A[a-zA-Z0-9]+\z/.match?(external_id)
    return if Position.exists?(external_id: external_id)

    save_position(external_id, row, puzzle_line(row))
  end

  def save_position(external_id, row, line)
    fen, solution = line
    return if Position.exists?(fen: fen)

    @ordinal_number += 1
    Position.create!(external_id: external_id, ordinal_number: @ordinal_number, fen: fen, solution: solution,
                     source: "https://lichess.org/training/#{external_id}",
                     levels: [ level_for(row.fetch("Rating")) ], subcategories: subcategories_for(row.fetch("Themes")))
  end

  def puzzle_line(row)
    game = Chess::Game.load_fen(validated_fen(row.fetch("FEN")))
    setup_move, *solution = row.fetch("Moves").split
    raise ArgumentError, "Missing Lichess puzzle solution" if solution.empty?

    game.move(setup_move)
    [ game.board.to_fen, solution.map { |move| game.move(move).sub(/=[qrbn]/, &:upcase) }.join(" ") ]
  end

  def validated_fen(fen)
    board, _, _, _, halfmove, fullmove = fen.split
    valid_clocks = [ halfmove, fullmove ].all? { |clock| clock.to_i < 1_000_000 }
    return fen if FenValidator.valid?(fen) && board.count("K") == 1 && board.count("k") == 1 && valid_clocks

    raise ArgumentError, "Invalid Lichess puzzle FEN"
  end

  def level_for(rating)
    @levels ||= Level.where.not(min_rating: nil).order(:ordinal_value).to_a
    @levels.find { |level| rating >= level.min_rating && (level.max_rating.nil? || rating <= level.max_rating) } ||
      raise(ActiveRecord::RecordNotFound, "No level covers Lichess puzzle rating #{rating}")
  end

  def subcategories_for(themes)
    slugs = themes.map { |theme| THEME_SLUGS.fetch(theme) { theme.underscore.dasherize } }
    Subcategory.where(slug: slugs)
  end
end
