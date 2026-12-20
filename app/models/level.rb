class Level < ApplicationRecord
  slug_columns :name

  has_and_belongs_to_many :positions

  validates :name, presence: true
  validates :slug, presence: true, uniqueness: true
  validates :ordinal_value, numericality: { only_integer: true }
end
