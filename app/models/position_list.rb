class PositionList < ApplicationRecord
  slug_columns :name

  belongs_to :account
  has_and_belongs_to_many :positions

  scope :visible, -> { where(visible: true) }

  validates :name, presence: true
  validates :slug, presence: true, uniqueness: { scope: :account_id }

  def to_param
    slug
  end

  def archive!
    update!(visible: false)
  end
end
