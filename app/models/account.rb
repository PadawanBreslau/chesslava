class Account < ApplicationRecord
  devise :database_authenticatable, :registerable, :validatable, :lockable
end
