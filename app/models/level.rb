class Level < ApplicationRecord
  slug_columns :name

  has_and_belongs_to_many :positions

  validates :name, presence: true
  validates :slug, presence: true, uniqueness: true
  validates :ordinal_value, numericality: { only_integer: true }
  validates :min_rating, presence: true, unless: -> { max_rating.nil? }
  validates :min_rating, numericality: { only_integer: true, greater_than_or_equal_to: 0 }, allow_nil: true
  validates :max_rating, numericality: { only_integer: true, greater_than_or_equal_to: ->(level) { level.min_rating || 0 } },
                         allow_nil: true
end
