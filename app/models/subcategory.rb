class Subcategory < ApplicationRecord
  slug_columns :name
  slug_options scope: :category_id

  belongs_to :category
  has_and_belongs_to_many :positions

  validates :name, presence: true
  validates :ordinal_number, numericality: { only_integer: true }
  validates :slug, presence: true, uniqueness: { scope: :category_id }
end
