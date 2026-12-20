class Administrator < ApplicationRecord
  devise :database_authenticatable, :validatable, :lockable
end
