module Frontend
  class SettingsController < StudioController
    before_action :authenticate_account!

    def show
      render inertia: "settings/show", props: { settings: settings, defaults: Account.column_defaults.slice(*Account::SETTINGS_FIELDS) }
    end

    def update
      current_account.assign_attributes(settings_params.slice(*Account::SETTINGS_FIELDS))
      assign_logo
      return redirect_to settings_path, status: :see_other, inertia: { errors: current_account.errors } unless current_account.save

      redirect_to settings_path, status: :see_other, inertia: { clear_history: current_account.saved_change_to_preferred_language? }
    end

    def logo
      attachment = current_account.logo
      return head :not_found unless attachment.attached?

      no_store
      response.headers["Content-Security-Policy"] = "default-src 'none'; style-src 'unsafe-inline'; sandbox"
      send_data attachment.download, type: attachment.content_type, disposition: "inline"
    end

    private

    def settings
      current_account.attributes.slice(*Account::SETTINGS_FIELDS).merge(logo: logo_props)
    end

    def logo_props
      return unless current_account.logo.attached?

      { url: logo_settings_path(v: current_account.logo.blob_id), name: current_account.logo.filename.to_s }
    end

    def settings_params
      @settings_params ||= params.expect(settings: [ *Account::SETTINGS_FIELDS, :logo, :remove_logo ])
    end

    def assign_logo
      upload = settings_params[:logo]
      if upload.is_a?(ActionDispatch::Http::UploadedFile)
        current_account.logo = upload
        # Logos are served as-is; don't decode user-supplied images on the server.
        current_account.logo.blob.analyzed = true
      elsif ActiveModel::Type::Boolean.new.cast(settings_params[:remove_logo])
        current_account.logo = nil
      end
    end
  end
end
