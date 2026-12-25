class Position < ApplicationRecord
  jsonb_accessor :metadata,
                 player_white: :string,
                 player_black: :string,
                 place: :string,
                 year: :integer,
                 description: :string,
                 source: :string
  has_and_belongs_to_many :levels
  has_and_belongs_to_many :direct_categories, class_name: "Category"
  has_and_belongs_to_many :subcategories
  has_and_belongs_to_many :position_lists
  has_many :position_votes, dependent: :delete_all

  validates :ordinal_number, numericality: { only_integer: true }, uniqueness: true
  validates :fen, presence: true, uniqueness: true, fen: true
  validates :external_id, uniqueness: true, allow_nil: true

  def to_param
    ordinal_number.to_s
  end

  def categories
    Category.where(id: direct_categories.select(:id))
            .or(Category.where(id: subcategories.select(:category_id)))
  end
end
