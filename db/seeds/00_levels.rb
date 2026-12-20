[
  [ "Beginner", "Simple one-move tactics.", 1 ],
  [ "Intermediate", "Short combinations.", 2 ]
].each do |name, description, ordinal_value|
  Level.find_or_initialize_by(name: name).update!(description: description, ordinal_value: ordinal_value)
end
