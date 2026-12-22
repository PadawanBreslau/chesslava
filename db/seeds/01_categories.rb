[
  [ "Tactics", "Tactical motifs", 1, [ [ "Checkmate", 1 ], [ "Forks", 2 ], [ "Pins", 3 ], [ "Discovered attacks", 4 ] ] ],
  [ "Endgames", "Practical endgame ideas", 2, [ [ "King and pawn", 1 ], [ "Rook endgames", 2 ], [ "Pawn breakthroughs", 3 ] ] ],
  [ "Opening", "Opening principles and traps", 3, [ [ "Development", 1 ], [ "King safety", 2 ], [ "Central control", 3 ] ] ],
  [ "Strategy", "Long-term positional plans", 4, [ [ "Weak squares", 1 ], [ "Open files", 2 ], [ "Piece activity", 3 ] ] ]
].each do |name, description, ordinal_number, subcategories|
  category = Category.find_or_initialize_by(name: name)
  category.update!(description: description, ordinal_number: ordinal_number)

  subcategories.each do |subcategory_name, subcategory_number|
    Subcategory.find_or_initialize_by(category: category, name: subcategory_name)
      .update!(ordinal_number: subcategory_number)
  end
end
