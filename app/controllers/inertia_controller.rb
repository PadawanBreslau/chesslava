# frozen_string_literal: true

class InertiaController < ApplicationController
  around_action :with_studio_locale

  inertia_share signedIn: -> { account_signed_in? }
  inertia_share locale: -> { I18n.locale.to_s }

  private

  def with_studio_locale(&action)
    I18n.with_locale(StudioLocale.resolve(current_account&.preferred_language), &action)
  end
end
