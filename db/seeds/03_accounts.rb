[
  [ "player@example.test", "example passphrase" ],
  [ "coach@example.test", "example passphrase" ]
].each do |email, password|
  account = Account.find_or_initialize_by(email: email)
  account.password = password if account.new_record?
  account.save!
end
