# frozen_string_literal: true

class InertiaController < ApplicationController
  around_action :with_studio_locale
  rescue_from ActiveRecord::RecordNotFound, with: :use_studio_not_found

  inertia_share signedIn: -> { account_signed_in? }
  inertia_share locale: -> { I18n.locale.to_s }

  private

  def use_studio_not_found(error)
    request.set_header("action_dispatch.show_detailed_exceptions", false) if request.format.html?
    raise error
  end

  def with_studio_locale(&action)
    I18n.with_locale(StudioLocale.resolve(current_account&.preferred_language), &action)
  end
end
