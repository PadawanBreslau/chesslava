class Account < ApplicationRecord
  devise :database_authenticatable, :validatable, :lockable
end
