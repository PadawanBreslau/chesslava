administrator = Administrator.find_or_initialize_by(email: "admin@example.test")
administrator.password = "Password1!" if administrator.new_record?
administrator.save!
