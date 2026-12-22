class Account < ApplicationRecord
  devise :database_authenticatable, :validatable, :lockable

  has_many :position_lists, dependent: :destroy
end
