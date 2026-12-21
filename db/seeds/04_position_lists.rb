[
  [ "player@example.test", "Checkmate practice", "Checkmate positions." ],
  [ "player@example.test", "Opening practice", "Opening positions." ],
  [ "coach@example.test", "Intermediate tactics", "More challenging positions." ]
].each do |email, name, description|
  account = Account.find_by!(email: email)
  list = PositionList.find_or_initialize_by(account: account, name: name)
  list.update!(description: description, visible: true)
  list.positions = Position.limit(2).to_a
end
