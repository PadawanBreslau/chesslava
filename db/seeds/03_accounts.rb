[
  [ "player@example.test", "Password1!" ],
  [ "coach@example.test", "Password1!" ]
].each do |email, password|
  account = Account.find_or_initialize_by(email: email)
  account.password = password if account.new_record?
  account.save!
end
