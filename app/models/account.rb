class Account < ApplicationRecord
  devise :database_authenticatable, :validatable, :lockable, :timeoutable

  has_many :position_lists, dependent: :destroy
end
