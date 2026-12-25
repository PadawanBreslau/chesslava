class Account < ApplicationRecord
  SETTINGS_FIELDS = %w[
    creator_name creator_club creator_role creator_contact printable_footer_note
    preferred_language notation board_theme position_grid_columns no_confirmation_needed
  ].freeze
  LOGO_TYPES = %w[image/png image/jpeg image/svg+xml].freeze

  devise :database_authenticatable, :validatable, :lockable, :timeoutable

  has_many :position_lists, dependent: :destroy
  has_many :position_votes, dependent: :destroy
  has_one_attached :logo

  validates :creator_name, :creator_club, :creator_role, :creator_contact, length: { maximum: 255 }
  validates :printable_footer_note, length: { maximum: 2000 }
  validates :preferred_language, inclusion: { in: StudioLocale::LANGUAGES }
  validates :notation, inclusion: { in: %w[letters figurine] }
  validates :board_theme, inclusion: { in: %w[terracotta tournament-green slate-blue walnut] }
  validates :position_grid_columns, inclusion: { in: 2..8 }
  validates :no_confirmation_needed, inclusion: { in: [ true, false ] }
  validate :validate_logo_upload

  private

  def validate_logo_upload
    upload = attachment_changes["logo"].try(:attachable)
    return unless upload.is_a?(ActionDispatch::Http::UploadedFile)

    errors.add(:logo, :unsupported_format) unless LOGO_TYPES.include?(Marcel::MimeType.for(upload.tempfile))
    errors.add(:logo, :too_large) if upload.size > 2.megabytes
  end
end
