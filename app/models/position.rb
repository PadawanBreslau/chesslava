class Position < ApplicationRecord
  METADATA_KEYS = %w[ player_white player_black place year description source ].freeze

  has_and_belongs_to_many :levels
  has_and_belongs_to_many :direct_categories, class_name: "Category"
  has_and_belongs_to_many :subcategories

  validates :ordinal_number, numericality: { only_integer: true }, uniqueness: true
  validates :fen, presence: true, uniqueness: true, fen: true
  validate :validate_metadata_keys

  def categories
    Category.where(id: direct_categories.select(:id))
            .or(Category.where(id: subcategories.select(:category_id)))
  end

  private

  def validate_metadata_keys
    return if metadata.nil? || (metadata.is_a?(Hash) && (metadata.keys - METADATA_KEYS).empty?)

    errors.add(:metadata, "must be an object with only these keys: #{METADATA_KEYS.join(', ')}")
  end
end
