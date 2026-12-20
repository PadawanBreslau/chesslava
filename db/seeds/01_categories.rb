tactics = Category.find_or_initialize_by(name: "Tactics")
tactics.update!(description: "Tactical motifs", ordinal_number: 1)

[ [ "Checkmate", 1 ], [ "Forks", 2 ] ].each do |name, ordinal_number|
  Subcategory.find_or_initialize_by(category: tactics, name: name).update!(ordinal_number: ordinal_number)
end
