class Administrator < ApplicationRecord
  devise :database_authenticatable, :validatable, :lockable, :timeoutable
end
