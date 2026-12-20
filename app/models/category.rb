class Category < ApplicationRecord
  slug_columns :name

  has_many :subcategories, -> { order(:ordinal_number) }, dependent: :restrict_with_error
  has_and_belongs_to_many :direct_positions, class_name: "Position"

  validates :name, presence: true
  validates :ordinal_number, numericality: { only_integer: true }
  validates :slug, presence: true, uniqueness: true

  def positions
    Position.where(id: direct_positions.select(:id))
            .or(Position.where(id: Position.joins(:subcategories).where(subcategories: { category_id: id }).select(:id)))
  end
end
